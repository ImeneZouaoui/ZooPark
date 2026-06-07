import psycopg2
import psycopg2.extras 

def connect():
  conn = psycopg2.connect(
    dbname = "", 	 #à compléter 
    user="",     	 #à compléter 
    password = "",   #à compléter 
    cursor_factory = psycopg2.extras.NamedTupleCursor
  )
  conn.autocommit = True
  conn.set_client_encoding('UTF8')
  return conn 
