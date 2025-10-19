import psycopg2
import psycopg2.extras

#================== THEO ==================#

def connect():
  conn = psycopg2.connect(
    host = 'localhost',
    dbname = 'postgres',
    user= 'postgres',
    password = '*heh84wyHIqm!',
    cursor_factory = psycopg2.extras.NamedTupleCursor
  )
  conn.autocommit = True
  return conn

#================== THEO UNIV ==================#

# def connect():
#   conn = psycopg2.connect(
#     host = 'sqletud.u-pem.fr',
#     dbname = 'theo.bryant_db',
#     password = 'bryanttnayrb',
#     cursor_factory = psycopg2.extras.NamedTupleCursor
#   )
#   conn.autocommit = True
#   return conn

#================== MOHAMED ==================#

# def connect():
#   conn = psycopg2.connect(
#     host = 'sqletud.u-pem.fr',
#     dbname = 'mohamed.majouli_db',
#     password = 'Manouba93@',
#     cursor_factory = psycopg2.extras.NamedTupleCursor
#   )
#   conn.autocommit = True
#   return conn