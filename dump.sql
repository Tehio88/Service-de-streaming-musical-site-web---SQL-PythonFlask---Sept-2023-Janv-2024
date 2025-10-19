--
-- Drop tables
--

DROP TABLE IF EXISTS Artiste CASCADE;
DROP TABLE IF EXISTS Role CASCADE;
DROP TABLE IF EXISTS Groupe CASCADE;
DROP TABLE IF EXISTS Morceau CASCADE;
DROP TABLE IF EXISTS Album CASCADE;
DROP TABLE IF EXISTS Playlist CASCADE;
DROP TABLE IF EXISTS Utilisateur CASCADE;
DROP TABLE IF EXISTS Suit CASCADE;
DROP TABLE IF EXISTS Est_Abonne CASCADE;
DROP TABLE IF EXISTS A_acces CASCADE;
DROP TABLE IF EXISTS Concerne CASCADE;
DROP TABLE IF EXISTS Ecoute CASCADE;
DROP TABLE IF EXISTS Appartient CASCADE;
DROP TABLE IF EXISTS Intervient CASCADE;
DROP TABLE IF EXISTS Joue CASCADE;

--
-- Create table Artiste
--


CREATE TABLE Artiste (
	idArt serial primary key,
	nomA varchar(25) not null,
	prenom varchar(25) not null,
	nationalite varchar(25) not null,
	dateNaiss date not null,
	dateDeces date
);

--
-- Create table Role
--

CREATE TABLE Role (
	idR serial primary key,
	nomR varchar(50) not null,
	dateArriv date not null,
	dateDepart date

);

--
-- Create table Groupe
--

CREATE TABLE Groupe (
	idGrp serial primary key,
	nomScene varchar(50) not null,
	dateCrea date not null,
	nationalite varchar(25) not null,
	genre varchar(15) not null
);

--
-- Create table Morceau
--

CREATE TABLE Morceau (
	idMorc serial primary key,
	titreM varchar(100) not null,
	duree interval not null,
	paroles text,
	audio bytea,
	idGrp integer,
	FOREIGN KEY (idGrp) REFERENCES Groupe(idGrp)
);

--
-- Create table Album
--

CREATE TABLE Album (
	idAlb serial primary key,
	intitule varchar(100) not null,
	dateParut date not null,
	imgCouv varchar(15),
	descriptA text
);


--
-- Create table Utilisateur
--

CREATE TABLE Utilisateur (
	pseudo varchar(50) primary key,
	email varchar(100) not null,
	dateInsc date not null,
	mdp varchar(100) not null
);


--
-- Create table Playlist
--

CREATE TABLE Playlist (
	idPlay serial primary key,
	titreP varchar(100) not null,
	descriptP text,
	type varchar(6) not null,
	pseudo varchar(50),
	FOREIGN KEY (pseudo) REFERENCES Utilisateur(pseudo)
);


--
-- Create table Suit
--

CREATE TABLE Suit (
	pseudo varchar(50),
	pseudosuivi varchar(50),
	PRIMARY KEY(pseudo, pseudosuivi),
	FOREIGN KEY (pseudo)  REFERENCES Utilisateur(pseudo),
	FOREIGN KEY (pseudosuivi) REFERENCES Utilisateur(pseudo)
);

--
-- Create table Est_Abonne
--

CREATE TABLE Est_Abonne (
	pseudo varchar(50),
	idGrp integer,
	PRIMARY KEY(pseudo, idGrp),
	FOREIGN KEY (pseudo)  REFERENCES Utilisateur(pseudo),
	FOREIGN KEY (idGrp) REFERENCES Groupe(idGrp)
);

--
-- Create table A_acces
--

CREATE TABLE A_acces (
	pseudo varchar(50),
	idPlay integer,
	PRIMARY KEY(pseudo, idPlay),
	FOREIGN KEY (pseudo)  REFERENCES Utilisateur(pseudo),
	FOREIGN KEY (idPlay) REFERENCES Playlist(idPlay)
);

--
-- Create table Concerne
--

CREATE TABLE Concerne (
	idMorc integer,
	idPlay integer,
	PRIMARY KEY(idMorc, idPlay),
	FOREIGN KEY (idMorc) REFERENCES Morceau(idMorc),
	FOREIGN KEY (idPlay) REFERENCES Playlist(idPlay)
);

--
-- Create table Ecoute
--

CREATE TABLE Ecoute (
	idMorc integer,
	pseudo varchar(50),
	dateEcoute date,
	PRIMARY KEY(idMorc, pseudo),
	FOREIGN KEY (idMorc) REFERENCES Morceau(idMorc),
	FOREIGN KEY (pseudo) REFERENCES Utilisateur(pseudo) 
);

--
-- Create table Appartient
--

CREATE TABLE Appartient (
	idMorc integer,
	idAlb integer,
	PRIMARY KEY(idMorc, idAlb),
	FOREIGN KEY (idMorc) REFERENCES Morceau(idMorc),
 	FOREIGN KEY (idAlb) REFERENCES Album(idAlb)
);

--
-- Create table Intervient
--

CREATE TABLE Intervient (
	idMorc integer,
	idArt integer,
	PRIMARY KEY(idMorc, idArt),
	FOREIGN KEY (idMorc) REFERENCES Morceau(idMorc),
 	FOREIGN KEY (idArt) REFERENCES Artiste(idArt)
);

--
-- Create table Joue
--

CREATE TABLE Joue (
	idArt integer,
	idR integer,
	idGrp integer,
	PRIMARY KEY(idArt, idR, idGrp),
	FOREIGN KEY (idArt) REFERENCES Artiste(idArt),
	FOREIGN KEY (idR) REFERENCES Role(idR),
	FOREIGN KEY (idGrp) REFERENCES Groupe(idGrp)
);

--
-- Data for Artiste
--

INSERT INTO Artiste (nomA, prenom, nationalite, dateNaiss, dateDeces) VALUES 
('Cephus', 'Kiari Kendrell', 'Américain', '1991-12-14', NULL), -- Migos
('Marshal', 'Quavious Keyate', 'Américain', '1991-04-02', NULL), -- Migos
('Ball', 'Kirsnik Khari', 'Américain', '1994-06-18', '2022-11-01'), -- Migos
('Fenty', 'Robyn Rihanna', 'Barbadienne', '1988-02-20', NULL), 
('Bangalter', 'Thomas', 'Français', '1975-01-03', NULL), -- Daf Punk
('de Homem-Christo', 'Guy-Manuel', 'Français', '1974-02-08', NULL), -- Daf Punk
('Seba', 'Jun', 'Japonais', '1974-02-07', '2010-02-26'), -- Nujabes
('Duckworth', 'Kendrick Lamar', 'Américain', '1987-06-17', NULL),
('Swift', 'Taylor', 'Américaine', '1989-12-13', NULL),
('Hallyday', 'Johnny', 'Français', '1943-06-15', '2017-12-05'),
('Sakamoto', 'Ryuichi', 'Japonais', '1952-01-17', '2023-03-28'),
('di Fiore','Clément Enzo Florian', 'Français', '1990-10-19', NULL), -- Népal
('Kaaris', 'Okou', 'Français', '1980-01-30', NULL),
('Davis', 'Miles', 'Américain', '1926-05-26', '1991-09-28'),
('Fenton', 'Vincent', 'Français', '1990-01-08', NULL), -- FKJ
('Houston', 'Whitney', 'Américaine', '1963-08-09', '2012-02-11'),
('Lennon', 'John', 'Britannique', '1940-10-09', '1980-12-08'), -- The Beatles
('McCartney', 'Paul', 'Britannique', '1942-06-18', NULL), -- The Beatles
('Harrison', 'George', 'Britannique', '1943-02-25', '2001-11-29'), -- The Beatles
('Starr', 'Ringo', 'Britannique', '1940-07-07', NULL), -- The Beatles
('Park', 'Jae-sang', 'Coréen', '1977-12-31', NULL); -- Psy

--
-- Data for Role
--

INSERT INTO Role (nomR, dateArriv, dateDepart) VALUES
('Rappeur', '2011-03-10', '2020-01-14'), -- Migos
('Rappeur', '2011-03-10', '2020-01-14'), -- Migos
('Rappeur', '2011-03-10', '2019-01-31'), -- Migos
('Chanteuse Principal', '2011-06-05', NULL), -- Rihanna
('Guitariste', '2000-03-23', '2022-05-27'), -- Daft Punk 
('Tambourineur', '2000-03-23', '2022-05-27'), -- Daft Punk
('DJ', '1993-05-02', NULL), -- Nujabes
('Chanteur Principal', '2015-04-02', NULL), -- Kendrick Lamar
('Chanteuse Principal', '2011-06-05', NULL), -- Taylor Swift
('Chanteur Principal', '1962-08-30', NULL), -- Johnny Halliday 
('Pianiste', '1998-12-05', NULL), -- Ryuichi Sakamoto
('Rappeur', '2003-10-03', NULL), -- Nepal
('Rappeur', '2003-10-03', '2023-10-03'), -- Kaaris
('Trompettiste', '1944-09-26', NULL), -- Miles Davis
('Musicien', '2017-09-12', NULL), -- FKJ
('Chanteuse Principal', '1977-01-01', '1999-04-15'), -- Whitney Houston
('Guitariste', '1960-10-09', '1980-01-01'), -- The Beatles
('Bassiste', '1960-10-09', '1975-01-01'), -- The Beatles
('Saxophoniste', '1960-10-09', '1988-01-01'), -- The Beatles
('Batteur', '1960-10-09', '1988-01-01'), -- The Beatles
('Chanteur', '1988-05-24', NULL); -- Psy
--
-- Data for Groupe
--

INSERT INTO Groupe (nomScene, dateCrea, nationalite, genre) VALUES 
('Migos', '2008-01-01', 'Etats-Unis', 'Rap'),
('Rihanna', '2006-10-24', 'Etats-Unis', 'Pop'),
('Daft Punk', '1993-01-01', 'France', 'Electronique'),
('Nujabes', '2003-07-12', 'Japon', 'Jazz'),
('Kendrick Lamar', '2008-01-01', 'Etats-Unis', 'Rap'),
('Taylor Swift', '2007-12-12', 'Etats-Unis', 'Pop'),
('Johnny Halliday', '2000-03-03', 'France', 'Pop'),
('Ryuichi Sakamoto', '1999-12-04', 'Japon', 'Jazz'),
('Népal', '2006-02-17', 'France', 'Rap'),
('Kaaris', '2008-10-01', 'France', 'Rap'),
('Miles Davis', '1944-09-25', 'Etats-Unis', 'Pop'),
('FKJ', '2019-09-11', 'France', 'Jazz'),
('Whitney Houston', '1977-04-07', 'Etats-Unis', 'Pop'),
('The Beatles', '1960-10-09', 'Royaume_Uni', 'Rock'),
('Psy', '1999-12-01', 'Corée du Sud', 'Pop');

--
-- Data for Morceau
--
INSERT INTO Morceau (titreM, duree, paroles, idGrp) VALUES
('Aruarian Dance', '04:11', NULL, 4),
('Light on the Land', '3:55', NULL, 4),
('Alright', '3:15', ' Alls my life I has to fight,  Alls my life I Hard times like, yah! Bad trips like, yah! Nazareth, I`m  up Homie, you  up But if God got us then we gon` be alright we gon` be alright we gon` be alright We gon` be alright Do you hear me, do you feel me? We gon be alright we gon be alright Huh? We gon` be alright we gon` be alright Do you hear me, do you feel me? We gon` be alright Uh, and when I wake up I recognize you`re lookin` at me for the pay cut But  be looking at you from the face down What MAC-11 even boom with the bass down Schemin`! And let me tell you bout my life Painkillers only put me in the twilight Where pretty  and Benjamin is the highlight Now tell my mama I love her but this what I like Lord knows', 5),
('LOYALTY', '04:00', 'I said I`m geeked and I`m fired up (fired, fire) All I want tonight is just get higher (high, high, high) Girl, you look so good, it`s to die for (die for) Ooh, that good, its to die for (on fire) It`s a secret society All we ask is trust (All we ask is trust) All we got is us Loyalty, loyalty, loyalty Loyalty, loyalty, loyalty Kung Fu Kenny now My resume is real enough for two millenniums A better way to make a wave, stop defendin` them I meditate and moderate all of my wins again I`m hangin` on the fence again I`m always on your mind I put my lyric and my lifeline on the line And ain`t no limit when I might shine, might grind You rollin` with it at the right time, right now (Only for the dollar sign)', 5),
('Swimming Pools', '03:35', 'Pour up (drank), head shot (drank) Sit down (drank), stand up (drank) Pass out (drank), wake up (drank) Faded (drank), faded (drank) Now I done grew up Round some people living their life in bottles Granddaddy had the golden flask Back ****** every day in Chicago Some people like the way it feels Some people wanna kill their sorrows Some people wanna fit in with the popular That was my problem I was in the dark room Loud tunes, looking to make a vow soon That Im a get ****** up, fillin up my cup I see the crowd mood Changing by the minute and the record on repeat Took a sip, then another sip, then somebody said to me:', 5),
('Bad and Boujee', '05:34', 'You know young rich ****** You know so we never really had no old money We got a whole lot of new money though, hah (If Young Metro dont trust you Im gon shoot ya) Raindrop, drop top (drop top) Smokin on cookie in the hotbox (cookie ]****** on your ***** she a thot, thot, thot (thot) Cookin up **** in the crockpot, (pot) We came from nothi to somethin ***** (hey) I don trust nobody grip the trigger (nobody) Call up the gang, they come and get you (gang) Cry me a river, give you a tissue (hey) My ***** is bad and boujee (bad) Cookin up **** with an Uzi (blaow) My ****** is savage, ruthless (savage) We got 30s and 100 rounds too (grrah) My ***** is bad and boujee (bad)', 1),
('Get Lucky', '04:08', 'Like the legend of the phoenix, huh All ends with beginnings What keeps the planet spinning, ah The force from the beginning, hm, look Weve come too far To give up who we are So lets raise the bar And our cups to the stars Shes up all night til the sun Im up all night to get some Shes up all night for good fun Im up all night to get lucky Were up all night til the sun Were up all night to get some Were up all night for good fun Were up all night to get lucky Were up all night to get lucky Were up all night to get lucky Were up all night to get lucky Were up all night to get lucky', 3),
('Umbrella', '03:56', 'Gyeah, Rihanna Good Girl Gone Bad Take three, action No clouds in my storms Let it rain, I hydroplane into fame Comin down like the Dow Jones When the clouds come, we gone We Roc-A-Fellas We fly higher than weather And she flies it better You know me, in anticipation for precipitation Stack chips for the rainy day Jay, Rain Man is back with Little Miss Sunshine Rihanna, where you at? You had my heart, and well never be worlds apart Maybe in magazines, but youll still be my star Baby cause in the dark, you cant see shiny cars And thats when you need me there With you, Ill always share Because when the sun shines, well shine together Told you Ill be here forever Said Ill always be your friend Took an oath', 2),
('Shake it Off', '03:40', 'I stay out too late Got nothing in my brain Thats what people say, mmm-mmm Thats what people say, mmm-mmm I go on too many dates [chuckle] But I cant make them stay At least thats what people say, mmm-mmm Thats what people say, mmm-mmm But I keep cruising Cant stop, wont stop moving Its like I got this music In my mind Saying, Its gonna be alright. Cause the players gonna play, play, play, play, play And the haters gonna hate, hate, hate, hate, hate Baby, Im just gonna shake, shake, shake, shake, shake I shake it off, I shake it off Heart-breakers gonna break, break, break, break, break And the ****** gonna fake, fake, fake, fake, fake Baby, Im just gonna shake, shake, shake, shake, shake I shake it off', 6),
('Allumer le feu', '05:30', 'Tourner le temps à l`orage Revenir à l`état sauvage Forcer les portes, les barrages Sortir le loup de sa cage Sentir le vent qui se déchaîne Battre le sang dans nos veines', 7),
('Merry Christmas Mr. Lawrence', '04:49', NULL, 8),
('Rien d`spécial', '04:40', 'Space J`en ai vu plein d`ces gars Attitudes de kissman mais ils ont rien d`spécial Que on tape des barres Tout l`monde dans la pièce a capté, on fait mine de rien voir', 9),
('Zoo', '04:49', '4124 Sevran Back to the future 2-7, 2-7', 10),
('Blue in Green', '05:38', NULL, 11),
('Ylang Ylang', '03:33', NULL, 12),
(' I Will Always Love You', '04:32', 'If I should stay I would only be in your way So I`ll go, but I know I`ll think of you every step of the way', 13),
('Hey Jude', '07:10', 'Hey Jude, don`t make it bad Take a sad song and make it better Remember to let her into your heart Then you can start to make it better', 14),
('Gangnam Style', '3:40',  '오빤 강남스타일 강남스타일 낮에는 따사로운 인간적인 여자 커피 한잔의 여유를 아는 품격 있는 여자 밤이 오면 심장이 뜨거워지는 여자 그런 반전 있는 여자', 15);



--
-- Data for Album
--

INSERT INTO Album (intitule, dateParut, imgCouv, descriptA) VALUES 
('Modal Soul', '2000-05-23',  'MS.jpg', 'L`un des albums les plus acclames de Nujabes.'),
('DAMN', '2012-11-09',  'DAMN.jpg', 'L`album emblematique de Kendrick Lamar.'),
('Random Access Memories', '1991-09-24', 'RAM.png', 'L`album qui a catapulte les Daft Punk au sommet de la musique.'),
('Culture', '2009-10-22', 'CULTURE.jpg', 'L`album le plus attendu du trio dAtlanta.'),
('Good Girl Gone Bad', '2013-04-13', 'GGGB.jpg', NULL),
('1989', '2017-10-27', '1989.jpg', 'L`album a remporté le prix de l`Album de l`année aux Grammy Awards 2016. Cela permet à Taylor Swift d`entrer dans l`histoire de la musique'),
('Ce que je sais', '1998-01-24', 'CQJS.jpg', '41ᵉ album studio de Johnny Hallyday. L`album est réalisé et composé par Pascal Obispo'),
('THREE', '2012-03-14', '3.jpg', 'Réecouter les classiques de Ryuchi Sakamoto.'),
('Adios Bahamas', '2020-03-14', 'AB.jpg', 'Laissez vous transporter dans le monde de Népal.'),
('Or Noir', '2013-10-21', 'OR.jpg', 'De nombreux observateurs du rap considèrent cet album, et sa réédition, comme l`un des plus importants de l`histoire du rap français'),
('Kind Of Blue', '1957-08-17', 'KOB.jpg', 'Kind of Blue a été considéré par de nombreux critiques comme le meilleur album de jazz, le chef-d`œuvre de Miles Davis, et un des plus grands albums de tous les temps.'),
('Ylang Ylang EP', '2019-12-12', 'YL_YL.jpg ', 'Une douceur expérimentale signé FKJ'),
('The Bodyguard', '1992-04-12', 'BG.jpg', 'Elle a remporté en 1994 le Grammy Award de l`album de l`année'),
('Hey Jude Single', '1992-04-12', 'HJ.jpg', NULL),
('SIX RULES', '2012-07-15', 'GS.jpg', ' EP du rappeur/chanteur sud-coréen Psy');

--
-- Data for Utilisateur
--

INSERT INTO Utilisateur VALUES 
('alice123', 'alice@bing.com', '2003-11-08', '$2b$12$07lSh.vE9698ng1lLqr2wecGv8.q1qnEvznwvs4RtyFZWx6pGLLQ6'), -- merveilles
('bob456', 'bob@firefox.de', '2000-11-09', '$2b$12$yPP/UGHwFby8KmqWCQyTJ.dvXCaEeADQEOVXHLNDLHpD9gv4EYPFO'), -- bricoleur
('charlie789', 'charlie@outlook.fr', '2009-05-15', '$2b$12$n1eg3Fgdq4tOfiup7C10Huk0ylYnbvZOe5B7EiOmMghczHpv6kNNq'), -- chocolaterie
('david01', 'david@yahoo.com', '2010-10-20', '$2b$12$8LaUisnhL8rmHuyx74ncLOMslPFLBXuPqiD8ZFJDFf8NX2lflEM46'), -- bowie
('toto01', 'toto@gmail.com', '2022-11-20', '$2b$12$yjHqveGKg76e3CR2Z8EjZebl.SWTvnuNxMbx5zEZyhesjEVGZjVx.'), -- leboss
('emma77', 'em46@yahoo.uk', '2007-10-20', '$2b$12$eGtTUKrEH8pedxCZmCpFre5lG9cHLahR6mBpDF/jTS3sINu6p1MOO'), -- watson
('nathan90345', 'nath08@bing.pl', '1998-06-10', '$2b$12$8B2oNa1Avi34qX3PWJ9jjer2S0REtLUpDpPWupRBVheCH.v.dsSXK'), -- drake
('charlotte3', 'charlottef@firefox.fr', '2006-06-02', '$2b$12$46odPkWWknbcD5PIcbuo7.sC2n1F5pMwdQga08gcYT9cOEPcdEETu'), -- fraises
('theob', 'theob@gmail.com', '2023-12-09', '$2b$12$bQsfi6BxcYuK4yBWuOTrV.3Pqzu.IeTPt.R1AkIQU1sLtnmc5LsVm'); -- thewave

--
-- Data for Playlist
--


INSERT INTO Playlist (titreP, descriptP, type, pseudo) VALUES
('Playlist Pop Hit', 'Les meilleurs tubes pop du moment', 'privé', 'alice123'),
('Mes favoris personnels', 'Ma collection de chansons préférées', 'privé', 'bob456'),
('Top 100', 'Revivez les incontournables de lannée', 'public', 'david01'),
('Old School Hits', 'Une berceuse remplie de nostalgie !', 'public', 'bob456'),
('Nouvelle vague', 'Surfez sur la vague musicale', 'public', 'theob'),
('Jazz Chill', 'Selection reposante de sons Jazzy', 'public', 'nathan90345');


--
-- Data for Suit
--

INSERT INTO Suit (pseudo, pseudosuivi) VALUES 
('alice123', 'charlie789'),
('toto01', 'david01'),
('toto01', 'bob456'),
('charlie789', 'toto01'),
('theob', 'alice123'),
('theob', 'nathan90345'),
('theob', 'charlie789'),
('theob', 'bob456'),
('theob', 'david01'),
('theob', 'emma77'),
('theob', 'charlotte3'),
('nathan90345', 'charlotte3'),
('nathan90345', 'emma77'),
('nathan90345', 'theob');



--
-- Data for Est_abonne
--

INSERT INTO Est_Abonne (pseudo, idGrp) VALUES 
('alice123', 1),
('alice123', 9),
('alice123', 6),
('bob456', 1),
('bob456', 2),
('toto01', 1),
('toto01', 4),
('charlie789', 4),
('charlotte3', 5),
('charlotte3', 11),
('charlotte3', 14),
('charlotte3', 15),
('emma77', 4),
('bob456', 4),
('theob', 1),
('theob', 9),
('theob', 5),
('theob', 7),
('theob', 11),
('theob', 13),
('theob', 15),
('nathan90345', 1),
('nathan90345', 3),
('nathan90345', 6),
('nathan90345', 7),
('nathan90345', 9),
('nathan90345', 11),
('nathan90345', 13),
('nathan90345', 14),
('nathan90345', 15);



--
-- Data for A_acces
--
INSERT INTO A_acces (pseudo, idPlay) VALUES 
('theob', 1),
('toto01', 2),


--
-- Data for Concerne
--
INSERT INTO Concerne (idMorc, idPlay) VALUES 
(1, 2),
(2, 1),
(3, 2),
(4, 2),
(5, 1),
(6, 1),
(6, 3),
(3, 3),
(2, 3),
(5, 4),
(6, 4),
(8, 5),
(1, 6),
(2, 6),
(11, 6),
(14, 6),
(15, 6);


--
-- Data for Ecoute
--

INSERT INTO Ecoute (idMorc, pseudo, dateEcoute) VALUES 
(1, 'david01', '2012-04-13'),
(3, 'david01', '2012-04-13'),
(5, 'toto01', '2013-03-31'),
(4, 'toto01', '1999-11-12'),
(6, 'toto01', '2019-08-24'),
(2, 'alice123', '2013-12-03'),
(5, 'alice123', '2014-01-01'),
(2, 'charlie789', '2020-10-14'),
(1, 'charlie789', '2020-10-13'),
(2, 'bob456', '2022-09-17');

--
-- Data for Appartient
--

INSERT INTO Appartient (idMorc, idAlb) VALUES 
(1, 1),
(2, 1),
(3, 2),
(4, 2),
(5, 2),
(6, 4),
(7, 3),
(8, 5),
(9, 6),
(10, 7),
(11, 8),
(12, 9),
(13, 10),
(14, 11),
(15, 12),
(16, 13),
(17, 14),
(18, 15);


--
-- Data for Intervient
--

INSERT INTO Intervient (idMorc, idArt) VALUES 
(3, 1),
(2, 11),
(4, 2),
(15, 7),
(4, 4);


--
-- Data for Joue
--

INSERT INTO Joue (idArt, idR, idGrp) VALUES 
(1, 1, 1),
(2, 2, 1),
(3, 3, 1),
(4, 4, 2),
(5, 5, 3),
(6, 6, 3),
(7, 7, 4),
(8, 8, 5),
(9, 9, 6),
(10, 10, 7),
(11, 11, 8),
(12, 12, 9),
(13, 13, 10),
(14, 14, 11),
(15, 15, 12),
(16, 16, 13),
(17, 17, 14),
(18, 18, 14),
(19, 19, 14),
(20, 20, 14),
(21, 21, 15);


CREATE VIEW RapportEcoutes AS (
	SELECT M.idMorc AS idMorc, M.titreM AS titreM,
    COUNT(DISTINCT E.pseudo) AS nombrePersonnesEcoute,
    COUNT(E.pseudo) AS nombreEcoutesUniques,
    COUNT(DISTINCT P.idPlay) AS nombrePartagesPlaylists
	FROM Morceau M
	JOIN
	    Ecoute E ON M.idMorc = E.idMorc
	LEFT JOIN
	    Concerne C ON M.idMorc = C.idMorc
	LEFT JOIN
	    Playlist P ON C.idPlay = P.idPlay
	WHERE type = 'public'
	GROUP BY
	    M.idMorc, M.titreM
);


