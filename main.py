import db
import time
from datetime import datetime
from flask import Flask, render_template, request, redirect, url_for, session
from passlib.context import CryptContext 
password_ctx=CryptContext(schemes=['bcrypt'])


app = Flask(__name__)
app.secret_key = b'c326b55452af1d69351cec39eb5f9eb674480ab90982dc8aee444653205846a1'


@app.route("/accueil")
def accueil():


  # Récupération des informations
  with db.connect() as conn:
    with conn.cursor() as cur:
      
      cur.execute("SELECT idgrp, idmorc, titreM, nomScene FROM groupe NATURAL JOIN morceau NATURAL JOIN RapportEcoutes  ORDER BY rapportecoutes.nombrepersonnesecoute desc LIMIT 3")
      top_titres = cur.fetchall()

      cur.execute("SELECT idgrp, nomScene, count(idGrp) AS abos FROM groupe NATURAL JOIN est_abonne GROUP BY nomScene, idgrp ORDER BY abos desc LIMIT 3")
      top_groupes = cur.fetchall()

      cur.execute("SELECT * FROM album ORDER BY dateparut desc LIMIT 3")
      derniers_alb = cur.fetchall()


  return render_template("accueil.html", top_titres = top_titres, top_groupes = top_groupes, derniers_alb = derniers_alb)


#================== RECHERCHE ==================#


@app.route("/recherche")
def recherche():
  return render_template("recherche.html")

@app.route("/traitement_recherche",  methods=["POST"])
def traitement_recherche():

  # Récupération du formulaire
  erreur = False
  recherche = request.form.get("recherche")


  with db.connect() as conn:
    with conn.cursor() as cur:

        cur.execute("SELECT idMorc, titrem FROM morceau  NATURAL JOIN groupe WHERE titrem ILIKE %s or nomScene ILIKE %s", ('%' + recherche + '%', '%' + recherche + '%',))
        morceaux = cur.fetchall()

        cur.execute("SELECT distinct idGrp, nomScene FROM groupe WHERE nomScene ILIKE %s or genre ILIKE %s or nationalite ILIKE %s", ('%' + recherche + '%', '%' + recherche + '%', recherche,))
        groupes = cur.fetchall()

        cur.execute("SELECT distinct idAlb, intitule, imgCouv FROM album WHERE intitule ILIKE %s", ('%' + recherche + '%',))
        albums = cur.fetchall()

        cur.execute("SELECT distinct idPlay, titrep, pseudo, type FROM playlist WHERE titrep ILIKE %s or pseudo ILIKE %s or type ILIKE %s", ('%' + recherche + '%', '%' + recherche + '%', '%' + recherche + '%',))
        playlists = cur.fetchall()


  # True si la recherche ne donne aucun résultats
  if morceaux == [] and groupes == [] and albums == [] and playlists == []:
    erreur = True

  if recherche:
      if erreur == True:
        return render_template("recherche.html", message="Malheureusement, ce que vous cherchez n'existe pas !")
      else:
        return render_template("resultat_recherche.html", playlists = playlists, morceaux = morceaux, groupes = groupes, albums = albums, recherche = recherche)
  else:
    return redirect(url_for("recherche"))


#================== GROUPE ==================#


@app.route("/groupe/<idgrp>")
def groupe_detail(idgrp):

    # Gestion du bouton d'abonnement à un groupe
    abonnement = False

    # Récupération des informations du groupe
    with db.connect() as conn:
        with conn.cursor() as cur:
            
          cur.execute("SELECT DISTINCT idmorc, titrem, nomscene FROM groupe NATURAL JOIN morceau WHERE idgrp = %s", (idgrp,))
          morceaux = cur.fetchall()

          cur.execute("SELECT DISTINCT idalb, intitule FROM morceau NATURAL JOIN appartient NATURAL JOIN album WHERE idgrp = %s", (idgrp,))
          albums = cur.fetchall()

          cur.execute("SELECT nomA, prenom, nationalite, dateNaiss, dateDeces, nomR, dateArriv, dateDepart FROM artiste NATURAL JOIN joue NATURAL JOIN role WHERE idgrp = %s", (idgrp,))
          artistes = cur.fetchall()


    # affichage du bouton s'abonner ou se désabonner en fonction du profil connecté
    if "login" in session:
      with db.connect() as conn:
        with conn.cursor() as cur:
          cur.execute("SELECT * FROM est_abonne WHERE pseudo = %s and idgrp = %s", (session["login"], idgrp,))
          abonne = cur.fetchone()

      if abonne: # affichage du bouton se désabonner
        abonnement = True
        return render_template('groupe_detail.html', morceaux=morceaux, albums=albums, artistes=artistes, idgrp=idgrp, abonnement = abonnement)
      else: # affichage du bouton s'abonner
        abonnement = False
        return render_template('groupe_detail.html', morceaux=morceaux, albums=albums, artistes=artistes, idgrp=idgrp, abonnement = abonnement)


    if morceaux or albums or artistes:
        return render_template('groupe_detail.html', morceaux=morceaux, albums=albums, artistes=artistes, idgrp=idgrp, abonnement = abonnement)
    else:
        return render_template('erreur.html', message="Malheureusement, le groupe que vous cherchez n'existe pas !")

@app.route("/groupe/traitement_abonnement/<idgrp>")
def traitement_abonnement(idgrp):
  
  # Permet l'affichage d'un message selon si le profil connecté s'bonne ou se désabonne du groupe
  abonnement = -1

  if "login" in session:
    
    # Recherche si le profil connecté est déjà abonné au groupe
    with db.connect() as conn:
      with conn.cursor() as cur:
        cur.execute("SELECT pseudo, idgrp, nomscene FROM est_abonne NATURAL JOIN groupe WHERE pseudo = %s and idgrp = %s", (session["login"], idgrp))
        groupe_abo = cur.fetchall() 


    # Se désabonner
    if groupe_abo: 
      
      with db.connect() as conn:
        with conn.cursor() as cur:
          cur.execute("DELETE FROM est_abonne WHERE pseudo = %s and idgrp = %s", (session["login"], idgrp))

      abonnement = 1
      return render_template("groupe_abo.html", idgrp=idgrp, abonnement = abonnement, groupe_abo = groupe_abo)

    else: # S'abonner
      
      with db.connect() as conn:
        with conn.cursor() as cur:
          
          cur.execute("INSERT INTO est_abonne(pseudo, idgrp) VALUES (%s, %s)", (session["login"], idgrp))

          cur.execute("SELECT idgrp, nomscene FROM groupe WHERE idgrp = %s", (idgrp))
          groupe_abo = cur.fetchall()

      abonnement = 0
      return render_template("groupe_abo.html", idgrp=idgrp, abonnement = abonnement, groupe_abo = groupe_abo)
  else:
    return redirect(url_for("connexion"))


#================== MORCEAU ==================#


@app.route("/morceau/<idmorc>")
def morceau_detail(idmorc):

  # Récupération des informations du morceau
  with db.connect() as conn:
    with conn.cursor() as cur:
          
        cur.execute("SELECT idgrp, idmorc, nomscene, titrem, duree, paroles FROM groupe NATURAL JOIN morceau WHERE idmorc = %s", (idmorc,))
        morceaux = cur.fetchall()

        cur.execute("SELECT idgrp, nomA, prenom FROM joue NATURAL JOIN artiste NATURAL JOIN intervient WHERE idmorc = %s", (idmorc,))
        interventions = cur.fetchall()


  # Ajout du morceau dans une playlist
  if "login" in session:
    
    with db.connect() as conn:
      with conn.cursor() as cur:
        cur.execute("SELECT idplay, titrep FROM playlist WHERE pseudo = %s", (session["login"],))
        playlist = cur.fetchall()
    
    return render_template('morceau_detail.html', morceaux = morceaux, interventions = interventions, playlist = playlist)


  if morceaux or intervention:
      return render_template('morceau_detail.html', morceaux = morceaux, interventions = interventions)
  else:
      return render_template('erreur.html', message="Malheureusement, le morceau que vous cherchez n'existe pas !")

@app.route("/morceau/ajout_playlist/<idmorc>", methods=["POST"])
def ajout_playlist(idmorc):
    if "login" in session:
        
      # Reçu du formulaire
      liste_playlists = request.form.getlist("playlist")
      
      ajout = False
      nb_play = 0
        
      with db.connect() as conn:
        with conn.cursor() as cur:
          
          for i in liste_playlists:
            cur.execute("SELECT * FROM Concerne WHERE idmorc = %s AND idplay = %s", (idmorc, i,))
            existe_deja = cur.fetchone()
            
            # Si le morceau n'existe pas dans la playlist récupéré, alors il est ajouté dans cette dernière
            if not existe_deja:
              nb_play += 1
              cur.execute("INSERT INTO Concerne(idmorc, idplay) VALUES (%s, %s)", (idmorc, i,))

        if nb_play > 0:
          ajout = True
          return render_template("ajout_playlist.html", ajout = ajout)
        else:
           return render_template('erreur.html', message="Le morceau a déja été ajouté à la ou les playlists choisies !")
    else:
        return redirect(url_for("connexion"))

@app.route("/morceau/traitement_ecoute/<idmorc>")
def traitement_ecoute(idmorc):
  
  ecoute = -1

  if "login" in session:
    
    # Récupération de la date d'écoute du morceau
    dateEcoute = datetime.now().date()

    with db.connect() as conn:
      with conn.cursor() as cur:
        
        cur.execute("SELECT idmorc, pseudo, dateEcoute, titrem FROM ecoute NATURAL JOIN morceau WHERE idmorc = %s and pseudo = %s and dateEcoute = %s", (idmorc, session["login"], dateEcoute))
        morceau_ecoute = cur.fetchall()

    # Si le morceau a déjà été écouté 
    if morceau_ecoute:
      
      ecoute = 1

      return render_template("ecoute_morceau.html", idmorc=idmorc, ecoute = ecoute, morceau_ecoute = morceau_ecoute)
    else:

      with db.connect() as conn:
        with conn.cursor() as cur:
          
          cur.execute("INSERT INTO ecoute(idmorc, pseudo, dateEcoute) VALUES (%s, %s, %s)", (idmorc, session["login"], dateEcoute))
      
          cur.execute("SELECT idmorc, titrem FROM morceau WHERE idmorc = %s", (idmorc,))
          morceau_ecoute = cur.fetchall()

      ecoute = 0

      return render_template("ecoute_morceau.html", idmorc=idmorc, ecoute = ecoute, morceau_ecoute = morceau_ecoute)
  else:
    return redirect(url_for("connexion"))


#================== ALBUM ==================#


@app.route("/album/<idalb>")
def album_detail(idalb):


  # Récupération de l'album et des morceaux correspondants
  with db.connect() as conn:
    with conn.cursor() as cur:
          
        cur.execute("SELECT * FROM album WHERE idalb = %s", (idalb,))
        albums = cur.fetchone()

        cur.execute("SELECT idmorc, titrem FROM album NATURAL JOIN appartient NATURAL JOIN morceau WHERE idalb = %s", (idalb,))
        morceaux = cur.fetchall()


  if albums and morceaux:
    return render_template('album_detail.html', albums = albums, morceaux = morceaux)
  else:
    return render_template('erreur.html', message="Malheureusement, l'album que vous cherchez n'existe pas !")


#================== PLAYLIST ==================#


@app.route("/playlist/<idplay>")
def playlist_detail(idplay):


  # Récupération de la playlist et des morceaux correspondants
  with db.connect() as conn:
    with conn.cursor() as cur:
      
      cur.execute("SELECT * FROM Playlist NATURAL JOIN Utilisateur WHERE idPlay = %s", (idplay,))
      result = cur.fetchall()
      
      cur.execute("SELECT DISTINCT titreM, idMorc FROM Morceau NATURAL JOIN Concerne NATURAL JOIN Playlist WHERE idPlay = %s", (idplay,))
      result2 = cur.fetchall()
  

  if result and result2:
    return render_template("playlist_detail.html", info_playlist=result, info_morceaux=result2)
  else:
    return render_template('erreur.html', message="Malheureusement, vous ne pouvez pas accéder à la playlist !")

@app.route("/playlist_acces/<idplay>")
def playlist_acces(idplay):
  

  with db.connect() as conn:
    with conn.cursor() as cur:

      cur.execute("SELECT type FROM Playlist WHERE idPlay = %s", (idplay))
      public = cur.fetchall()

  # Recherche si le profil connecté suit le créateur de la playlist pour avoir accès à sa playlist privé
  if "login" in session:

    with db.connect() as conn:
      with conn.cursor() as cur:
        
        cur.execute("SELECT idPlay FROM a_acces WHERE idPlay = %s and pseudo = %s", (idplay, session["login"]))
        acces = cur.fetchall()

        cur.execute("SELECT type FROM Playlist WHERE idPlay = %s", (idplay))
        public = cur.fetchall()


    if acces:
      return redirect(url_for("playlist_detail", idplay=idplay))
    
    elif public[0].type == 'public':
      return redirect(url_for("playlist_detail", idplay=idplay))
    
    else:
      return render_template('erreur.html', message="Malheureusement, vous ne pouvez pas accéder à la playlist car vous ne suivez pas le créateur de la playlist !")

  # Accès à une playlist public sans connexion à un profil
  if public[0].type == 'public':
    return redirect(url_for("playlist_detail", idplay=idplay))
  else:
    return redirect(url_for("connexion"))

@app.route("/creation_playlist")
def creation_playlist():
  return render_template("playlist.html")

@app.route("/traitement_creation", methods=["POST"])
def traitement_creation():


  if "login" in session:
    
    # Reçu du formulaire
    nom_playlist = request.form.get("nom")
    description = request.form.get("description")
    type_playlist = request.form.get("type")

    # Création des playlist(s)
    with db.connect() as conn:
      with conn.cursor() as cur:
        cur.execute("INSERT INTO playlist(titrep, descriptp, type, pseudo) VALUES (%s, %s, %s, %s)", (nom_playlist, description, type_playlist, session["login"],))

    return redirect(url_for("connexion"))
  
  else:
    return redirect(url_for("connexion"))

@app.route("/edition_playlist/<idplay>")
def edition_playlist(idplay):
  
  # Récupération des morceaux présents dans la playlist
  with db.connect() as conn:
    with conn.cursor() as cur:
      
      cur.execute("SELECT idmorc, titrem, titrep FROM Playlist NATURAL JOIN Concerne NATURAL JOIN morceau WHERE idPlay = %s", (idplay,))
      liste_morceaux = cur.fetchall()

  if liste_morceaux:
    return render_template('edition_playlist.html', liste_morceaux = liste_morceaux)
  else:
    return render_template('erreur.html', message="Malheureusement, la playlist ne contient aucun morceau !")

  return redirect(url_for("connexion"))

@app.route("/traitement_suppression", methods=["POST"])
def traitement_suppression():
  
  # Reçu du formulaire
  liste_morceaux = request.form.getlist("morceau")

  # Suppression des morceaux choisis
  with db.connect() as conn:
    with conn.cursor() as cur:

      for i in liste_morceaux:
        cur.execute("DELETE FROM Concerne WHERE idMorc = %s", (i,))

  return redirect(url_for("connexion"))


#================== UTILISATEURS ==================#


@app.route("/utilisateur/<pseudo>")
def utilisateur_detail(pseudo):
  
  suit = False

  # Récupération des informations de l'utilisateur
  with db.connect() as conn:
    with conn.cursor() as cur:
        
      cur.execute("SELECT * FROM utilisateur WHERE pseudo = %s", (pseudo,))
      infos_utilisateur = cur.fetchone()

      cur.execute("SELECT * FROM Playlist WHERE pseudo = %s", (pseudo,))
      playlists = cur.fetchall()

  # affichage du bouton suivre ou ne plus suivre en fonction du profil connecté
  if "login" in session:
    with db.connect() as conn:
      with conn.cursor() as cur:
        cur.execute("SELECT * FROM suit WHERE pseudo = %s and pseudosuivi = %s", (session["login"], pseudo,))
        suit = cur.fetchone()

    if suit:
      suit = True
      return render_template("utilisateur_detail.html", infos_utilisateur = infos_utilisateur, playlists = playlists, suit = suit)

  return render_template("utilisateur_detail.html", infos_utilisateur = infos_utilisateur, playlists = playlists, suit = suit)

@app.route("/utilisateur_suivre/<pseudosuivi>")
def utilisateur_suivre(pseudosuivi):

  # Recherche si le profil connecté est déjà abonné à l'utilisateur
  if "login" in session:
    with db.connect() as conn:
      with conn.cursor() as cur:
        
        cur.execute("SELECT pseudo, pseudosuivi FROM suit WHERE pseudo = %s and pseudosuivi = %s", (session["login"], pseudosuivi))
        deja_abo = cur.fetchall()

    if deja_abo: # Ne plus suivre
      
      with db.connect() as conn:
        with conn.cursor() as cur:
          cur.execute("DELETE FROM suit WHERE pseudo = %s and pseudosuivi = %s", (session["login"], pseudosuivi))

          # Récupération des playlists de l'utilisateur
          with db.connect() as conn:
            with conn.cursor() as cur:
              cur.execute("SELECT idPlay FROM Playlist WHERE pseudo = %s", (pseudosuivi,))
              liste_playlist_ami = cur.fetchall()
          
          # Suppression de l'accès aux playlists
          with db.connect() as conn:
            with conn.cursor() as cur:
                if liste_playlist_ami:
                  for i in range(len(liste_playlist_ami)):
                    cur.execute("DELETE FROM a_acces WHERE pseudo = %s and idplay = %s", (session["login"], liste_playlist_ami[i]))

      return redirect(url_for('profil', pseudo = session["login"]))

    else: # Suivre
      
      with db.connect() as conn:
        with conn.cursor() as cur:
          cur.execute("INSERT INTO suit(pseudo, pseudosuivi) VALUES (%s, %s)", (session["login"], pseudosuivi))

      # Récupération des playlists de l'utilisateur
      with db.connect() as conn:
        with conn.cursor() as cur:
          cur.execute("SELECT idPlay FROM Playlist WHERE pseudo = %s", (pseudosuivi,))
          liste_playlist_ami = cur.fetchall()

          # Ajout de l'accès aux playlists
          if liste_playlist_ami:
            for i in range(len(liste_playlist_ami)):
              cur.execute("INSERT INTO a_acces(pseudo, idPlay) VALUES (%s, %s)", (session["login"], liste_playlist_ami[i]))

      return redirect(url_for('profil', pseudo = session["login"]))
  else:
    return redirect(url_for("connexion"))


#================== SUGGESTIONS PERSONNALISEES ==================#


@app.route("/suggestion")
def suggestion():

  # Récupération des suggestions personnalisées selon le profil connecté
  if "login" in session:
    with db.connect() as conn:
        with conn.cursor() as cur:

          cur.execute("SELECT DISTINCT mo.titreM, mo.idMorc, mo.idGrp, ecoute1.nomscene FROM (Ecoute NATURAL JOIN Morceau NATURAL JOIN Groupe) AS ecoute1 JOIN Morceau AS mo ON ecoute1.idGrp = mo.idGrp WHERE ecoute1.pseudo = %s AND mo.idMorc NOT IN (SELECT DISTINCT idMorc FROM Ecoute WHERE pseudo=%s)", (session["login"], session["login"]))
          sugg = cur.fetchall()
        
          cur.execute("SELECT DISTINCT idplay, titrep, titrem FROM Playlist NATURAL JOIN concerne NATURAL JOIN morceau WHERE idmorc IN(SELECT idMorc FROM Ecoute WHERE pseudo = %s)", (session["login"],))
          sugg2 = cur.fetchall()
  else:
    return redirect(url_for("connexion"))
  
  return render_template("suggestion.html", sugg = sugg, sugg2 = sugg2)


#================== CONNEXION / INSCRIPTION UTILISATEUR / PROFIL ==================#


@app.route("/connexion")
def connexion():

  # Renvoie directement la page du profil si un profil est déjà conecté
  if "login" in session:
    return redirect(url_for("profil", pseudo = session['login']))

  return render_template("connexion.html")

@app.route("/deconnexion")
def deconnexion():

  if "login" in session:
        session.pop("login")

  return render_template("connexion.html")

@app.route("/traitement_connexion", methods=["POST"])
def traitement_connexion():
  

  # Récupération du formulaire
  email = request.form.get("email")
  mdp = request.form.get("mdp")
    
  # Vérification de l'utilisateur
  with db.connect() as conn:
    with conn.cursor() as cur:
      cur.execute("SELECT mdp, pseudo FROM utilisateur WHERE email = %s", (email,))
      result = cur.fetchone()


  if result and mdp and password_ctx.verify(mdp, result[0]):
    session['login'] = result[1]
    return redirect(url_for('profil', pseudo = result[1]))
  
  else:
    return render_template("connexion.html")


@app.route("/premiere_connexion", methods=["POST"])
def premiere_connexion():
  
  # Récupération du formulaire
  pseudo = request.form.get("pseudo")
  email =  request.form.get("email")
  mdp = password_ctx.hash(request.form.get("mdp"))
  dateInsc = datetime.now()

  # Insertion des infos dans la bdd
  if pseudo and email and mdp:
    with db.connect() as conn:
      with conn.cursor() as cur:
        cur.execute("INSERT INTO utilisateur(pseudo, email, dateInsc, mdp) VALUES (%s, %s, %s, %s)", (pseudo, email, dateInsc, mdp))
    
    session['login'] = pseudo
    return render_template("profil.html", pseudo = pseudo)
  
  else:
    return redirect(url_for('connexion'))

@app.route("/profil/<pseudo>")
def profil(pseudo):
  
  # Récupération des informations du profil 
  with db.connect() as conn:
    with conn.cursor() as cur:
        
        cur.execute("SELECT idgrp, idmorc, titrem, nomScene FROM groupe NATURAL JOIN morceau NATURAL JOIN ecoute NATURAL JOIN utilisateur WHERE pseudo = %s ORDER BY dateEcoute desc", (pseudo,))
        ecoutes = cur.fetchall()

        cur.execute("SELECT pseudosuivi FROM suit WHERE pseudo = %s", (pseudo,))
        amis_suivis = cur.fetchall()

        cur.execute("SELECT idgrp, nomScene FROM est_abonne NATURAL JOIN groupe WHERE pseudo = %s", (pseudo,))
        groupes_suivis = cur.fetchall()

        cur.execute("SELECT * FROM playlist WHERE pseudo = %s;", (pseudo,))
        playlists = cur.fetchall()

  if pseudo:
    return render_template("profil.html", ecoutes = ecoutes, amis_suivis = amis_suivis, groupes_suivis = groupes_suivis, playlists = playlists, pseudo = pseudo)
  
  else:
    return render_template('erreur.html', message="Malheureusement, le profil que vous cherchez n'existe pas !")


if __name__ == '__main__':
  app.run()


