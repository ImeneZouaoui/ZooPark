import db 
from random import randint 
from datetime import date,datetime
from flask import Flask, render_template, request, redirect, url_for, session,flash
from passlib.context import CryptContext
from flask_bcrypt import Bcrypt


app = Flask(__name__)
app.secret_key = b'894573708f0bcae2270d40828e7edf698d8338b3f1d9785bb5b359480d299db6'
bcrypt = Bcrypt(app)
pwd_context = CryptContext(schemes=["pbkdf2_sha256"], deprecated="auto")

@app.route("/accueil")
def welcome(): 
    return render_template("accueil.html")

@app.route("/activites",methods=["GET"])
def activites() :
    semaine= ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"]
    date_visite=request.args.get("date_visite")
    heure_debut = request.args.get("heure_debut")
    heure_fin = request.args.get("heure_fin")
    current_date = date.today().isoformat()
    activites=[]
    jour=None
    if date_visite and heure_debut and heure_fin: 
        d = datetime.strptime(date_visite, "%Y-%m-%d").date()
        jour_index = d.weekday()
        jour= semaine[jour_index]
        print(jour)
        with db.connect() as conn:
            with conn.cursor() as cur:
                cur.execute('''SELECT a.idActivite,
                        STRING_AGG(e.nomE, ', ') AS especes,a.heure_debut,
                        a.heure_fin FROM activite AS a 
                        NATURAL JOIN fait AS f NATURAL JOIN espece AS e
                        WHERE f.jour = %s AND a.est_public = TRUE
                        AND a.heure_debut >= %s
                        AND a.heure_fin   <= %s
                        GROUP BY a.idActivite, a.heure_debut, a.heure_fin
                        ''',
                        (jour, heure_debut, heure_fin)
                        )
                activites= cur.fetchall()
                print("je suis ici")
                print(activites)

    return render_template("activites.html" ,current_date=current_date,activites=activites)

@app.route("/activites/<code>")
def activite(code): 
    print(code)
    return render_template("activite.html",activite=code)

@app.route("/animaux")
def espece():
    with db.connect() as conn:
        with conn.cursor() as cur :
            cur.execute("SELECT * FROM espece")
            espece = cur.fetchall()
    
    return render_template("animaux.html", espece=espece)

@app.route("/animaux/<int:idEspece>")
def page_espece(idEspece):

    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT * FROM espece WHERE idEspece = %s", (idEspece,))
            espece = cur.fetchone()

    if espece is None:
        return render_template("erreur.html", id=idEspece)

    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT idnom, sexe, signe_distinctif, date_arrivee, motif_arrivee,
                       date_depart, motif_depart
                FROM animal
                WHERE idEspece = %s
            """, (idEspece,))
            animaux = cur.fetchall()

    return render_template("animal.html",espece=espece,animaux=animaux)


@app.route("/identification")
def form_connexion():
    return render_template("identification.html")


@app.route("/inscription")
def form_inscription() :
    return render_template("inscription.html")

@app.route("/creer_id", methods=['POST'])
def creer_id():
    numSS = request.form.get("numSS")
    nom = request.form.get("nom")
    prenom = request.form.get("prenom")
    identifiant = request.form.get("identifiant")
    mot_de_passe = request.form.get("mot_de_passe")
    mot_de_passe_confirmer = request.form.get("mot_de_passe_confirmer")
    
    if mot_de_passe != mot_de_passe_confirmer:
        return "<h1>Les mots de passe ne correspondent pas</h1>"    
    #on verifie si il existe 
    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT numSS FROM employe WHERE numSS = %s AND nom = %s AND prenom = %s", (numSS, nom, prenom))
            employe_existe = cur.fetchone()
    
    if not employe_existe:
        return """
            <h1>Erreur</h1>
            <p>Vos informations ne correspondent à aucun employé.</p>
            <a href='/inscription'>Réessayer</a>
        """
    
    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT identifiant FROM employe WHERE numSS = %s AND identifiant IS NOT NULL", (numSS,))
            employe_inscrit = cur.fetchone()
    
    #on regarde si il est deja inscrit
    if employe_inscrit:
        return """
            <h1>Compte déjà créé</h1>
            <p>Vous avez déjà créé vos identifiants.</p>
            <a href='/identification'>Se connecter</a>
        """
    
    # pour hasher le mot
    hash_mdp = pwd_context.hash(mot_de_passe)

    
    # on met à jour la base 
    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                UPDATE employe 
                SET identifiant = %s, mot_de_passe = %s 
                WHERE numSS = %s
            """, (identifiant, hash_mdp, numSS))

    
    return redirect(url_for('form_connexion'))


@app.route("/mot_de_passe_oublie")
def mot_de_passe_oublie():
    return render_template("mot_de_passe_oublie.html")


@app.route("/verify_id", methods=['POST'])
def verify_id():
    numSS = request.form.get("numSS")
    nom = request.form.get("nom")
    prenom = request.form.get("prenom")
    identifiant = request.form.get("identifiant")
    
    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT numSS 
                FROM employe 
                WHERE identifiant = %s AND numSS = %s AND nom = %s AND prenom = %s
            """, (identifiant, numSS, nom, prenom))
            employe_existe = cur.fetchone()
    
    # Si employé n'existe pas
    if not employe_existe:
        return """
            <h1>Erreur</h1>
            <p>Les informations fournies ne correspondent pas.</p>
            <a href='/mot_de_passe_oublie'>Réessayer</a>
        """
    session['maj_id'] = identifiant
    return render_template('nouveau_mot_de_passe.html')

@app.route("/nouveau_mot_de_passe")
def nouveau_mot_de_passe():
    if 'maj_id' not in session:
        return redirect(url_for('mot_de_passe_oublie'))
    
    return render_template("nouveau_mot_de_passe.html")



@app.route("/changer_mot_de_passe", methods=['POST'])
def changer_mot_de_passe():
    if 'maj_id' not in session:
        return redirect(url_for('mot_de_passe_oublie'))
    
    identifiant = session['maj_id']
    nouveau_mdp = request.form.get("nouveau_mot_de_passe")
    confirmer_mdp = request.form.get("confirmer_mot_de_passe")
    
    if nouveau_mdp != confirmer_mdp :
        return """
            <h1>Erreur</h1>
            <p>Les mots de passe ne correspondent pas.</p>
            <a href='/nouveau_mot_de_passe'>Réessayer</a>
        """
    nouveau_hash = pwd_context.hash(nouveau_mdp)
    
    #on remet à jour l'id et le mdp dans la base
    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                UPDATE employe 
                SET mot_de_passe = %s 
                WHERE identifiant = %s
            """, (nouveau_hash, identifiant))
    
    #on nettoie la session
    session.pop('maj_id', None)
    return """
        <h1> Mot de passe modifié</h1>
        <p>Votre mot de passe a été changé avec succès.</p>
        <a href='/identification'>Se connecter</a>
    """

@app.route("/employe", methods=['GET', 'POST'])
def connexion():
    numSS2=None 
    actions = ["Ajout", "Suppression"]
    semaine = ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"]
    jours = request.args.get("jours", default=7, type=int)
    # 1) Cas POST : l'utilisateur soumet le formulaire de connexion
    if request.method == 'POST':
        form_type = request.form.get("form_type")
        if form_type == "fiche_employe":
            numSS2 = request.form.get("numSS")
        else : 
            identifiant = request.form.get("identifiant", "").strip()
            mot_de_passe = request.form.get("mot_de_passe", "").strip()

            with db.connect() as conn:
                with conn.cursor() as cur:
                    cur.execute(
                        "SELECT nom, prenom, mot_de_passe FROM employe WHERE identifiant = %s",
                        (identifiant,)
                    )
                    employe = cur.fetchone()

                if not employe:
                    return redirect(url_for('form_connexion'))

                nom, prenom, hash_mot_de_passe = employe

                if not hash_mot_de_passe:
                    return redirect(url_for('form_connexion'))

                if not pwd_context.verify(mot_de_passe, hash_mot_de_passe):
                    return redirect(url_for('form_connexion'))

                # connexion OK : on remplit la session puis on redirige en GET
                session['nom'] = nom
                session['prenom'] = prenom
                session['identifiant'] = identifiant
                session['hash_mot_de_passe'] = hash_mot_de_passe

            return redirect(url_for('connexion'))  # GET /employe

    # 2) Cas GET : afficher l'espace employé pour quelqu'un déjà connecté
    if 'identifiant' not in session or 'hash_mot_de_passe' not in session:
        return redirect(url_for('form_connexion'))

    identifiant = session['identifiant']
    hash_mot_de_passe = session['hash_mot_de_passe']

    with db.connect() as conn: 
        with conn.cursor() as cur:
            cur.execute(
                '''SELECT e.numSS , e.nom , e.prenom,e.adresse,e.dateNaissance,
                          e.est_gestionnaire,e.idStock,e1.nomE
                   FROM employe e
                   LEFT JOIN espece e1 ON e.numSS = e1.numSS
                   WHERE e.identifiant = %s AND e.mot_de_passe = %s''',
                (identifiant, hash_mot_de_passe)
            )
            fiche_employe = cur.fetchone()

        if not fiche_employe:
            return redirect(url_for('form_connexion'))

        numss = fiche_employe[0]
        print('numss=',numss)

        with conn.cursor() as cur:
            cur.execute('''SELECT f.jour,a.idActivite,e.nomE,a.heure_debut,a.heure_fin
                    FROM participe p
                    JOIN activite a 
                        ON p.idActivite = a.idActivite
                    JOIN espece e 
                        ON p.idEspece = e.idEspece
                    JOIN fait f 
                        ON f.idActivite = a.idActivite
                    AND f.idEspece = e.idEspece
                    WHERE p.numSS = %s
                    ORDER BY f.jour ASC, a.heure_debut ASC''',
                    (numss,))
            edt_employe = cur.fetchall()
            print('edt_employe=',edt_employe)
        with conn.cursor() as cur:
            cur.execute(
                '''SELECT s.nomS
                   FROM affecte a
                   NATURAL JOIN secteur s
                   WHERE a.numSS = %s''',
                (numss,)
            )
            secteurs = cur.fetchall()

        with conn.cursor() as cur:
            cur.execute(
                '''SELECT e.nomE , e.regime_alimentaire ,e.nb_portees ,
                          e.nb_petits , e.menace , s.nomS 
                   FROM espece e
                   NATURAL JOIN secteur s  
                   WHERE e.numSS = %s''',
                (numss,)
            )
            fiches_especes = cur.fetchall()

        edt_especes = {}
        fiches_animaux = {}
        liste_employes={}

        for ligne in fiches_especes:
            espece = ligne.nome

            with conn.cursor() as cur:
                cur.execute('''SELECT f.jour , a.idActivite , a.heure_debut , a.heure_fin,a.est_public,
                    STRING_AGG(emp.nom || ' ' || emp.prenom , ', ') AS employes
                    FROM fait f JOIN activite a USING (idActivite)
                    JOIN espece e USING (idEspece) 
                    LEFT JOIN participe p ON p.idActivite = f.idActivite AND p.idEspece = f.idEspece
                    LEFT JOIN employe emp ON emp.numSS = p.numSS
                    WHERE e.nomE = %s
                    GROUP BY f.jour, a.idActivite, a.heure_debut, a.heure_fin 
                    ORDER BY f.jour ASC, a.heure_debut ASC''',
                    (espece,)
                )
                edt_especes[espece] = cur.fetchall()

            with conn.cursor() as cur:
                cur.execute(
                    '''SELECT idnom,sexe,signe_distinctif,
                             date_arrivee,motif_arrivee,
                             date_depart,motif_depart
                       FROM animal
                       NATURAL JOIN espece e
                       WHERE e.nomE = %s''',
                    (espece,)
                )
                fiches_animaux[espece] = cur.fetchall()
            with conn.cursor() as cur:
                cur.execute('''SELECT emp.numSS,
                    emp.nom || ' ' || emp.prenom AS nomComplet
                    FROM employe emp
                    JOIN affecte a ON a.numSS = emp.numSS
                    JOIN secteur s ON s.idsecteur = a.idsecteur
                    JOIN espece e ON e.idsecteur = s.idsecteur
                    WHERE e.nomE = %s''',(espece,))
                liste_employes[espece] = cur.fetchall()
                
        with conn.cursor() as cur:
            cur.execute('SELECT idActivite FROM activite')
            activites = cur.fetchall()

        with conn.cursor() as cur:
            cur.execute('''SELECT a.noma, a.quantite_disponible, s.noms 
                        FROM aliment a LEFT JOIN stock s ON a.idstock = s.idstock 
                        ORDER BY a.noma''')
            stocks = cur.fetchall()
        
        with conn.cursor() as cur:
            cur.execute("""
                WITH nb_animaux_par_espece AS (
                    SELECT 
                        e.idEspece,
                        c.idAliment,
                        COUNT(an.idnom) AS nb_animaux,
                        c.quantite_journaliere
                    FROM consomme c
                    JOIN espece e ON e.idEspece = c.idEspece
                    JOIN animal an ON an.idEspece = e.idEspece
                    GROUP BY e.idEspece, c.idAliment, c.quantite_journaliere
                )
                SELECT
                    al.nomA,
                    SUM(na.quantite_journaliere * na.nb_animaux * %s) AS besoin_total,
                    al.quantite_disponible
                FROM aliment al
                JOIN nb_animaux_par_espece na ON na.idAliment = al.idAliment
                GROUP BY al.nomA, al.quantite_disponible
                ORDER BY al.nomA;
            """, (jours,))
            besoins_ligne = cur.fetchall()
            besoins = {ligne[0]: ligne[1] for ligne in besoins_ligne}
        
        liste_employe_selectionne=None
        fiche_employe_selectionne=None
        with conn.cursor() as cur:
            cur.execute('''SELECT numSS , nom||' '||prenom as nomcomplet
                        FROM employe ''')
            liste_employe_selectionne = cur.fetchall()
            print(liste_employe_selectionne)
        if numSS2:
            with conn.cursor() as cur:
                cur.execute('''SELECT  e.numSS,e.nom , e.prenom,e.adresse,e.dateNaissance,
                            STRING_AGG(s.nomS, ', ') as secteurs
                            FROM employe e LEFT JOIN affecte a ON a.numSS = e.numSS
                            LEFT JOIN secteur s ON s.idsecteur = a.idsecteur
                            WHERE e.numSS=%s 
                            GROUP BY e.numSS, e.nom, e.prenom, e.adresse, e.dateNaissance'''
                            ,(numSS2,))
                fiche_employe_selectionne = cur.fetchone()
                print("fiche=",fiche_employe_selectionne)
        liste_responsables=None
        with conn.cursor() as cur:
            cur.execute('''SELECT numSS , nom||' '||prenom as nomcomplet,nomE
                        FROM employe NATURAL JOIN espece ''')
            liste_responsables=cur.fetchall()
            print("fiche=",liste_responsables)
        
        couts_jour=None
        couts_semaine=None
        employes_max_jour=None
        employes_min_jour=None
        employes_max_semaine=None  
        employes_min_semaine=None
        employes_max_mois=None    
        employes_min_mois=None  
        employes_max_total=None
        employes_min_total=None
        activites_especes=None
        activites_semaine=None      
        activites_jours=None
        activites_employes=None
        aliments_jour=None
        aliments_semaine=None
        aliments_mois=None

        if fiche_employe[5] :    
            # Vue 1 : cout par animal jour et semaine 
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM cout_total_animal_jour")
                couts_jour = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM cout_total_animal_semaine")
                couts_semaine = cur.fetchall()
            
            # Vue 2 : activite des employes 
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employe_max_activites_jour")
                employes_max_jour = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employe_min_activites_jour")
                employes_min_jour = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employe_max_activites_semaine")
                employes_max_semaine = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employe_min_activites_semaine")
                employes_min_semaine = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employe_max_activites_mois")
                employes_max_mois = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employe_min_activites_mois")
                employes_min_mois = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employes_max_activites")
                employes_max_total = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM employes_min_activites")
                employes_min_total = cur.fetchall()
            
            # Vue 3 : activite reccurente
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM activites_recurrentes_par_espece")
                activites_especes = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM activites_recurrentes_par_jour")
                activites_jours = cur.fetchall()
            

            with conn.cursor() as cur:
                cur.execute("SELECT * FROM activites_recurrentes_par_semaine")
                activites_semaine = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM activites_recurrentes_par_employe")
                activites_employes = cur.fetchall()
            
            # Vue 4 : aliment necessaire
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM aliments_necessaires_jour")
                aliments_jour = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM aliments_necessaires_semaine")
                aliments_semaine = cur.fetchall()
            
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM aliments_necessaires_mois")
                aliments_mois = cur.fetchall()
    return render_template(
        "employe.html",
        fiche_employe=fiche_employe,
        edt_employe=edt_employe,
        secteurs=secteurs,
        fiches_especes=fiches_especes,
        edt_especes=edt_especes,
        fiches_animaux=fiches_animaux,
        activites=activites,
        semaine=semaine,
        actions=actions,
        liste_employes=liste_employes ,
        stocks=stocks,
        besoins=besoins,
        jours=jours,
        liste_employe_selectionne=liste_employe_selectionne,
        fiche_employe_selectionne=fiche_employe_selectionne,
        liste_responsables=liste_responsables,
        couts_jour=couts_jour,
        couts_semaine=couts_semaine,
        employes_max_jour=employes_max_jour,
        employes_min_jour=employes_min_jour,
        employes_max_semaine=employes_max_semaine,     
        employes_min_semaine=employes_min_semaine,     
        employes_max_mois=employes_max_mois,           
        employes_min_mois=employes_min_mois,         
        employes_max_total=employes_max_total,
        employes_min_total=employes_min_total,
        activites_especes=activites_especes,
        activites_semaine=activites_semaine,          
        activites_jours=activites_jours,
        activites_employes=activites_employes,
        aliments_jour=aliments_jour,
        aliments_semaine=aliments_semaine,
        aliments_mois=aliments_mois
    )

@app.route("/logout")
def logout():
    session.clear()
    flash("Vous êtes déconnecté")
    return redirect(url_for('form_connexion'))

 
@app.route('/maj_animal',methods=['POST'])
def maj_animal(): 
    nom=request.form.get("idnom")
    signe_distinctif=request.form.get("signe_distinctif") 
    date_depart=request.form.get("date_depart")
    motif_depart=request.form.get("motif_depart")
    if nom :
        with db.connect() as conn:  
                with conn.cursor() as cur:
                    cur.execute("""UPDATE animal SET signe_distinctif = %s,
                                date_depart = %s,
                                motif_depart = %s
                                WHERE idnom = %s """,
                                (signe_distinctif,date_depart,motif_depart,nom))
    return redirect(url_for('connexion'))

@app.route('/maj_activites',methods=['POST'])
def maj_activites(): 
    idActivite = request.form.get('activite')  
    jour = request.form.get('jour')            
    action = request.form.get('action', '').strip()      
    nomE = request.form.get('nomE')  

    print(f"idActivite='{idActivite}'")
    print(f"jour='{jour}'")
    print(f"action='{action}'")
    print(f"nomE='{nomE}'")          

    if not (idActivite and jour and action and nomE):
        return redirect(url_for('connexion'))
    with db.connect() as conn:  
        with conn.cursor() as cur:
            cur.execute('''SELECT idEspece FROM espece 
                        WHERE nomE = %s ''',(nomE,))
            idEspece=cur.fetchone()
        if action=='Ajout': 
            with conn.cursor() as cur:
                cur.execute('''INSERT INTO fait (idEspece, idActivite, jour)
                VALUES (%s, %s, %s) ON CONFLICT (idEspece, idActivite, jour) DO NOTHING''',
                (idEspece, idActivite, jour))
        elif action=='Suppression': 
            with conn.cursor() as cur:
                cur.execute('''DELETE FROM fait WHERE idEspece = %s 
                            AND idActivite = %s AND jour = %s ''',
                            (idEspece, idActivite, jour))
    return redirect(url_for('connexion'))

@app.route('/maj_employes',methods=['POST'])
def maj_employes(): 
    idActivite = request.form.get('activite')             
    action = request.form.get('action', '').strip()      
    nomE = request.form.get('nomE')
    numSS=request.form.get('employe') 

    print(f"idActivite='{idActivite}'")
    print(f"action='{action}'")
    print(f"nomE='{nomE}'")  
    print(f"employe='{numSS}'")         


    if not (idActivite and action and nomE and numSS):
        return redirect(url_for('connexion'))
    with db.connect() as conn:  
        with conn.cursor() as cur:
            cur.execute('''SELECT idEspece FROM espece 
                        WHERE nomE = %s ''',(nomE,))
            idEspece=cur.fetchone()
        if action=='Ajout': 
            print('je suis ici')
            with conn.cursor() as cur:
                cur.execute('''INSERT INTO participe (idActivite,idEspece,numSS)
                VALUES (%s, %s, %s) ON CONFLICT (idActivite,idEspece,numSS) DO NOTHING''',
                (idActivite,idEspece,numSS))
            print("lignes insérées :", cur.rowcount)
        elif action=='Suppression': 
            with conn.cursor() as cur:
                cur.execute('''DELETE FROM participe WHERE idEspece = %s 
                            AND idActivite = %s AND numSS = %s ''',
                            (idEspece,idActivite,numSS))
    return redirect(url_for('connexion'))

@app.route("/maj_fiche", methods=['POST'])
def maj_fiche():
    numSS = request.form.get("numSS")
    nom = request.form.get("nom")
    prenom = request.form.get("prenom")
    adresse = request.form.get("adresse")
    dateNaissance=request.form.get("datenaissance")

    with db.connect() as conn:
        if nom : 
            with conn.cursor() as cur:
                cur.execute("UPDATE employe SET nom = %s WHERE numSS = %s", (nom, numSS))
        if prenom : 
            with conn.cursor() as cur:
                cur.execute("UPDATE employe SET prenom = %s WHERE numSS = %s", (prenom, numSS))
        if adresse : 
            with conn.cursor() as cur:
                cur.execute("UPDATE employe SET adresse = %s WHERE numSS = %s", (adresse, numSS))
        if dateNaissance : 
            with conn.cursor() as cur:
                cur.execute("UPDATE employe SET dateNaissance = %s WHERE numSS = %s", (dateNaissance, numSS))
    return redirect(url_for('connexion'))

@app.route("/maj_responsable", methods=['POST'])
def maj_responsable():
    numSS = request.form.get("numSS")
    espece = request.form.get("nomE")

    with db.connect() as conn:
        with conn.cursor() as cur:
            cur.execute("UPDATE espece SET numSS = %s WHERE nomE = %s", (numSS,espece))
    return redirect(url_for('connexion'))


if __name__ == '__main__':
    app.run()