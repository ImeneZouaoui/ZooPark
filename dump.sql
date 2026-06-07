DROP TABLE IF EXISTS animal CASCADE;
DROP TABLE IF EXISTS espece CASCADE;
DROP TABLE IF EXISTS secteur CASCADE;
DROP TABLE IF EXISTS aliment CASCADE;
DROP TABLE IF EXISTS stock CASCADE;
DROP TABLE IF EXISTS activite CASCADE;
DROP TABLE IF EXISTS employe CASCADE;
DROP TABLE IF EXISTS consomme CASCADE;
DROP TABLE IF EXISTS fait CASCADE;
DROP TABLE IF EXISTS participe CASCADE;
DROP TABLE IF EXISTS affecte CASCADE;
DROP TABLE IF EXISTS assigne CASCADE;

CREATE TABLE secteur (
    idsecteur int PRIMARY KEY , 
    nomS varchar (100) NOT NULL UNIQUE
) ; 

CREATE TABLE stock (
    idStock serial PRIMARY KEY ,
    nomS varchar(30) NOT NULL UNIQUE
); 

CREATE TABLE employe (
    numSS varchar(20) PRIMARY KEY , 
    nom varchar(30) NOT NULL, 
    prenom varchar(30) NOT NULL, 
    adresse varchar(100) , 
    dateNaissance date , 
    est_gestionnaire boolean DEFAULT FALSE , 
    identifiant varchar(50) UNIQUE ,
    mot_de_passe varchar(100) , 
    idStock int references stock(idStock) ON DELETE SET NULL , 
    CONSTRAINT connexion UNIQUE(identifiant,mot_de_passe)
) ; 

CREATE TABLE espece (
    idEspece int PRIMARY KEY , 
    nomE varchar(50) NOT NULL UNIQUE , 
    esperance_vie INTERVAL NOT NULL, 
    regime_alimentaire varchar(40), 
    nb_portees int , 
    nb_petits int , 
    menace int CHECK (menace BETWEEN 0 AND 10 ),
    idsecteur int references secteur(idsecteur) ON DELETE RESTRICT , 
    numSS varchar(20) references employe(numSS) ON DELETE SET NULL
); 

CREATE TABLE animal (
    idnom varchar(40) PRIMARY KEY , 
    sexe char(1) , 
    signe_distinctif varchar(50) , 
    date_arrivee  date NOT NULL ,
    motif_arrivee varchar(10) CHECK (motif_arrivee IN ('naissance', 'transfert')), 
    date_depart date , 
    motif_depart varchar(10) CHECK (motif_depart IN ('mort', 'transfert')) , 
    idEspece int references espece(idEspece) ON DELETE CASCADE 
) ; 

CREATE TABLE aliment (
    idaliment serial PRIMARY KEY , 
    nomA varchar(30) NOT NULL UNIQUE, 
    quantite_necessaire numeric(6,1) ,
    quantite_disponible numeric(6,1),
    idStock int references stock(idStock) ON DELETE SET NULL
); 

CREATE TABLE activite (
    idActivite varchar(40) PRIMARY KEY , 
    heure_debut time NOT NULL,
    heure_fin time NOT NULL,
    est_public boolean ,
    CHECK (heure_fin > heure_debut)
);

CREATE TABLE consomme (
    idEspece int references espece(idEspece)  ON DELETE CASCADE , 
    idaliment int references aliment(idaliment)ON DELETE CASCADE, 
    quantite_journaliere numeric(6,1) , 
    primary key(idEspece,idaliment)
); 

CREATE TABLE fait ( 
    idEspece int references espece(idEspece) ON DELETE CASCADE,
    idActivite varchar(25) references activite(idActivite)ON DELETE CASCADE, 
    jour varchar(10) , 
    primary key(idEspece,idActivite,jour)
); 

CREATE TABLE affecte (
    idsecteur int references secteur(idsecteur)ON DELETE CASCADE,
    numSS varchar(20) references employe(numSS)ON DELETE CASCADE ,
    primary key(idsecteur,numSS)
); 

CREATE TABLE participe (
    idActivite varchar(25) references activite(idActivite)ON DELETE CASCADE,
    idEspece int references espece(idEspece)ON DELETE CASCADE ,
    numSS varchar(20) references employe(numSS)ON DELETE CASCADE, 
    primary key(idActivite,numSS) 
); 

CREATE TABLE assigne(
    numSS1 varchar(20) references employe(numSS)ON DELETE CASCADE, 
    numSS2 varchar(20) references employe(numSS)ON DELETE CASCADE, 
    poste varchar(15) NOT NULL , 
    primary key(numSS1,numSS2),
    CHECK (numSS1 <> numSS2)
); 


INSERT INTO secteur(idsecteur,nomS) VALUES 
(1, 'Mammiferes d''afrique'),
(2, 'Mammiferes d''asie'),
(3, 'Mammiferes d''amerique'),
(4, 'Mammiferes d''europe'),
(5, 'Mammiferes d''oceanie'),
(6, 'Oiseaux d''afrique'),
(7, 'Oiseaux d''asie'),
(8, 'Oiseaux d''amerique'),
(9, 'Oiseaux d''europe'),
(10, 'Oiseaux d''oceanie'),
(11, 'Reptiles d''afrique'),
(12, 'Reptiles d''asie'),
(13, 'Reptiles Amérique'),
(14, 'Reptiles Europe'),
(15, 'Reptiles Océanie'),
(16, 'Amphibiens d''afrique'),
(17, 'Amphibiens d''asie'),
(18, 'Amphibiens d''amerique'),
(19, 'Amphibiens d''europe'),
(20, 'Amphibiens d''oceanie');

INSERT INTO stock(nomS) VALUES 
('stock_viande'),
('stock_poisson'),
('stock_fruits'),
('stock_feuilles'),
('stock_insectes'),
('stock_graines');

INSERT INTO employe (numSS, nom, prenom, adresse, dateNaissance, est_gestionnaire, identifiant, mot_de_passe, idStock) VALUES
('185057800001234', 'Martin', 'Alice', '12 rue de la Paix, Paris', '2001-03-12', false, NULL, NULL, NULL),
('185057800001235', 'Dupont', 'Jean', '34 rue Saint-Honore, Paris', '2000-07-21', false, NULL, NULL, NULL),
('185057800001236', 'Moreau', 'Claire', '56 boulevard Saint-Germain, Paris', '1982-11-05', false, NULL, NULL, NULL),
('185057800001237', 'Bernard', 'Pierre', '78 rue Lafayette, Paris', '1992-01-30', false, NULL, NULL, NULL),
('185057800001238', 'Thomas', 'Sophie', '23 avenue des Champs, Paris', '1989-09-17', false, NULL, NULL, NULL),
('185057800001239', 'Robert', 'Luc', '45 rue du Port, Paris', '1986-06-11', false, NULL, NULL, NULL),
('185057800001240', 'Richard', 'Emma', '67 avenue Jean Jaures, Paris', '1991-02-25', true, NULL, NULL, 1),
('185057800001241', 'Petit', 'Julien', '12 rue Victor Hugo, Paris', '1999-08-08', true, NULL, NULL, 2),
('185057800001242', 'Durand', 'Laura', '89 boulevard Voltaire, Paris', '1997-12-12', true, NULL, NULL, 3),
('185057800001243', 'Leroy', 'Nicolas', '34 rue Nationale, Paris', '1984-05-19', true, NULL, NULL, 4),
('185057800001244', 'Roux', 'Camille', '56 avenue Republique, Paris', '2004-10-03', true, NULL, NULL, 5),
('185057800001245', 'Faure', 'Antoine', '78 rue Victor Hugo, Paris', '1987-07-14', true, NULL, NULL, 6),
('185057800001246', 'Cristiano', 'Messi', '23 avenue de la Gare, Paris', '1989-04-27', false, NULL, NULL, NULL),
('185057800001247', 'Ould Ali', 'Charles', '45 rue Saint-Martin, Paris', '2003-11-06', false, NULL, NULL, NULL),
('185057800001248', 'Lionel', 'Ronaldo', '67 boulevard du Midi, Paris', '1985-09-01', true, NULL, NULL, 1),
('185057800001249', 'Garnier', 'Lucas', '12 rue de l''Eglise, Paris', '1991-03-21', false, NULL, NULL, NULL),
('185057800001250', 'Vidal', 'Clara', '89 avenue Victor Hugo, Paris', '1988-12-11', false, NULL, NULL, NULL),
('185057800001251', 'Henry', 'Maxime', '34 rue du Parc, Paris', '2002-01-18', false, NULL, NULL, NULL),
('185057800001252', 'Renaud', 'Chloé', '56 boulevard Saint-Laurent, Paris', '1986-08-30', false, NULL, NULL, NULL),
('185057800001253', 'Marchand', 'Vincent', '78 avenue de la Liberte, Paris', '1990-05-15', true, NULL, NULL, 2),
('185057800001254', 'Giraud', 'Sarah', '23 rue des Fleurs, Paris', '1994-11-22', true, NULL, NULL, 3),
('185057800001255', 'Colin', 'Mathieu', '45 boulevard de la Paix, Paris', '1989-02-10', true, NULL, NULL, 4),
('185057800001256', 'Picard', 'Emma', '67 rue du Chateau, Paris', '1992-06-05', true, NULL, NULL, 5),
('185057800001257', 'Lemoine', 'Adrien', '12 avenue Victor Hugo, Paris', '2006-09-28', false, NULL, NULL, NULL),
('185057800001258', 'Martinez', 'Camille', '89 rue du Soleil, Paris', '1991-07-12', true, NULL, NULL, 6),
('185057800001259', 'Leclerc', 'Anais', '1 rue de Rivoli, Paris', '2006-10-18', false, NULL, NULL, NULL),
('185057800001260', 'Girard', 'Helene', '22 avenue Charles de Gaulle, Paris', '1983-12-06', true, NULL, NULL, 6),
('185057800001261', 'Mercier', 'Lucie', '8 impasse des Lilas, Paris', '1998-01-20', false, NULL, NULL, NULL),
('185057800001262', 'Perrin', 'Sébastien', '215 rue du Moulin, Paris', '1986-09-08', false, NULL, NULL, NULL),
('185057800001263', 'Barbier', 'Clara', '19 rue des Capucins, Paris', '2000-03-15', true, NULL, NULL, 5);

INSERT INTO espece(idEspece,nomE,esperance_vie,regime_alimentaire,nb_portees,nb_petits,menace,idsecteur,numSS) VALUES
(1,'Lion', '15 years', 'Carnivore', 1, 3, 7, 1, '185057800001234'),
(2,'Guepard', '12 years', 'Carnivore', 2, 3, 6, 1, '185057800001244'),
(3,'Girafe', '28 years', 'Herbivore', 1, 1, 5, 1, '185057800001234'),
(4,'Zebre', '25 years', 'Herbivore', 1, 1, 5, 1, '185057800001244'),
(5,'Suricate', '12 years', 'Insectivore', 2, 3, 3, 1, '185057800001234'),
(6,'Tigre du bengal', '20 years', 'Carnivore', 1, 3, 8, 2, '185057800001236'),
(7,'Leopard', '17 years', 'Carnivore', 2, 2, 6, 2, '185057800001246'),
(8,'Lemurien', '20 years', 'Omnivore', 1, 1, 4, 2, '185057800001236'),
(9,'Ours brun', '25 years', 'Omnivore', 1, 2, 5, 4, '185057800001243'),
(10,'Kangourou', '20 years', 'Herbivore', 1, 2, 4, 5, '185057800001244'),
(11,'Paon', '20 years', 'Omnivore', 1, 2, 3, 6, '185057800001245'),
(12,'Flamant rose', '30 years', 'Omnivore', 1, 1, 4, 6, '185057800001245'),
(13,'Perroquet', '50 years', 'Omnivore', 1, 1, 2, 7, '185057800001246'),
(14,'Cacatoes', '60 years', 'Omnivore', 1, 1, 2, 7, '185057800001256'),
(15,'Aigle', '25 years', 'Carnivore', 1, 2, 5, 9, '185057800001250'),
(16,'Toucan', '20 years', 'Frugivore', 1, 1, 3, 8, '185057800001258'),
(17,'Casoar', '40 years', 'Omnivore', 1, 1, 6, 10, '185057800001262'),
(18,'Crocodile du nil', '70 years', 'Carnivore', 1, 30, 7, 11, '185057800001245'),
(19,'Serpent constricteur', '25 years', 'Carnivore', 1, 10, 3, 12, '185057800001247'),
(20,'Cameleon', '6 years', 'Insectivore', 1, 5, 2, 12, '185057800001247'),
(21,'Iguane', '20 years', 'Herbivore', 1, 10, 2, 13, '185057800001257'),
(22,'Lezard ocelle', '15 years', 'Insectivore', 1, 5, 2, 14, '185057800001255'),
(23,'Tortue', '80 years', 'Herbivore', 1, 10, 1, 15, '185057800001263'),
(24,'Crapaud', '12 years', 'Insectivore', 1, 200, 2, 16, '185057800001245'),
(25,'Grenouille d''amazonie', '10 years', 'Insectivore', 1, 50, 3, 18, '185057800001257'),
(26,'Axolotl', '15 years', 'Carnivore', 1, 50, 4, 18, '185057800001257'),
(27,'Triton', '12 years', 'Carnivore', 1, 30, 2, 18, '185057800001257'),
(28,'Salamandre', '20 years', 'Carnivore', 1, 20, 3, 19, '185057800001259');

INSERT INTO animal (idnom, sexe, signe_distinctif, date_arrivee, motif_arrivee, date_depart, motif_depart, idEspece)VALUES
('Leo','M','crinière foncée','2021-04-12','naissance',NULL,NULL,1),
('Nala','F','tache oreille gauche','2022-06-30','naissance',NULL,NULL,1),
('Simba','M','cicatrice patte droite','2020-08-15','transfert','2023-03-10','transfert',1),
('Spotty','F','taches claires','2019-08-05','naissance',NULL,NULL,2),
('Flash','M','tache manquante patte arrière','2020-09-10','naissance','2022-07-05','mort',2),
('Melman','M','taches irrégulières','2019-05-08','naissance',NULL,NULL,3),
('Sophie','F','tache cœur cou','2020-09-12','naissance',NULL,NULL,3),
('Marty','M','rayures épaisses','2018-03-05','naissance',NULL,NULL,4),
('Zelda','F','rayures fines','2019-06-10','naissance',NULL,NULL,4),
('Timon','M','yeux noirs cerclés','2019-09-10','naissance',NULL,NULL,5),
('Pumbaa','F','nez rose','2020-11-12','naissance',NULL,NULL,5),
('ShereKhan','M','rayures épaisses','2020-05-15','transfert',NULL,NULL,6),
('Kumari','F','queue tachetée','2021-11-20','naissance',NULL,NULL,6),
('Bagheera','M','pelage sombre','2021-03-25','transfert',NULL,NULL,7),
('Luna','F','tache au front','2022-01-18','naissance',NULL,NULL,7),
('KingJulian','M','queue rayée','2020-06-15','naissance',NULL,NULL,8),
('Maurice','M','yeux ronds','2021-08-20','transfert',NULL,NULL,8),
('Baloo','M','cicatrice oreille droite','2018-07-12','naissance','2022-12-01','mort',9),
('Joey','M','poche large','2021-02-20','naissance',NULL,NULL,10),
('Kylie','F','oreille droite pliée','2022-04-10','transfert',NULL,NULL,10),
('Peacock','M','plumes bleues brillantes','2018-04-01','transfert',NULL,NULL,11),
('Pavlova','F','queue courte','2019-05-15','naissance',NULL,NULL,11),
('Flamy','F','pattes longues','2020-03-10','naissance',NULL,NULL,12),
('Pinky','M','plumes roses claires','2021-07-12','naissance',NULL,NULL,12),
('Polly','F','plumes vertes','2017-07-12','transfert','2021-09-05','transfert',13),
('Rio','M','plumes rouges','2018-08-20','naissance',NULL,NULL,13),
('Coco','M','huppe jaune','2019-08-05','naissance',NULL,NULL,14),
('Lulu','F','huppe blanche','2020-10-12','naissance',NULL,NULL,14),
('EagleEye','M','serres larges','2016-09-15','transfert','2020-11-10','mort',15),
('Sky','F','ailes larges','2017-05-20','naissance',NULL,NULL,15),
('Touky','F','bec coloré','2020-11-20','naissance',NULL,NULL,16),
('Tico','M','plumes noires et jaunes','2021-03-18','naissance',NULL,NULL,16),
('Casper','M','crête rouge','2018-02-10','naissance','2022-08-12','transfert',17),
('Croc','M','dent manquante','2015-01-25','naissance','2023-01-05','mort',18),
('Python','F','serpent épais','2019-03-05','transfert',NULL,NULL,19),
('Camy','M','yeux verts','2020-07-10','naissance',NULL,NULL,20),
('Iggy','F','queue longue','2017-09-12','transfert','2022-04-20','mort',21),
('Lézo','M','taches sur dos','2021-06-08','naissance',NULL,NULL,22),
('Torty','F','carapace noire','2014-05-22','transfert',NULL,NULL,23),
('Froggy1','F','peau verte','2020-01-12','naissance',NULL,NULL,25),
('Froggy2','M','peau mouchetée','2021-02-20','naissance','2023-05-10','mort',25),
('Crapaud1','M','peau rugueuse','2018-07-30','naissance',NULL,NULL,24),
('Sally','M','points rouges','2019-03-15','naissance','2022-09-18','transfert',28),
('Axolotl1','F','nageoires longues','2021-08-12','naissance',NULL,NULL,26),
('Triton1','M','peau brillante','2020-04-05','naissance',NULL,NULL,27);

INSERT INTO aliment (nomA, quantite_necessaire, idStock, quantite_disponible)VALUES
('Viande', 30500.0, 1, 0),      
('Poisson', 4000.0, 2, 0),      
('Fruits', 25000.0, 3, 0),       
('Feuilles', 10000.0, 4, 0),     
('Insectes', 200.0, 5, 0),   
('Graines', 100.0, 6, 0);     

INSERT INTO activite (idActivite, heure_debut, heure_fin, est_public) VALUES
('Entretien_cages', '08:00', '09:00', false),
('Nourrissage_matin', '09:00', '09:30', false),
('Sortie_enclos_matin', '09:30', '12:00', true),
('Nourrissage_midi', '12:00', '12:30', true),
('Enrichissement', '13:00', '15:30', true),
('Sortie_enclos_soir', '15:30', '18:00', true),
('Nourrissage_soir', '18:00', '18:30', false);


INSERT INTO consomme (idEspece, idaliment, quantite_journaliere) VALUES
(1, 1, 3025.5),   
(2, 1, 2575.8),   
(3, 4, 5120.3),   
(4, 4, 3980.7),   
(5, 5, 520.5),    
(6, 1, 3075.4),   
(7, 1, 2840.6),   
(8, 1, 515.2),    
(8, 3, 1520.8),   
(9, 1, 2050.0),   
(9, 3, 1495.5),   
(10, 4, 3050.3),  
(11, 3, 510.0),   
(12, 3, 450.5),  
(13, 3, 315.8),  
(14, 3, 298.4),   
(15, 1, 1025.5),  
(16, 3, 205.7),   
(17, 3, 415.2),   
(18, 1, 5045.8), 
(19, 1, 1998.6),  
(20, 5, 105.4),   
(21, 4, 1015.9),  
(22, 5, 98.7),   
(23, 4, 2010.4),  
(24, 5, 205.8),   
(25, 5, 152.6),   
(26, 1, 215.3),  
(27, 1, 254.7),   
(28, 1, 310.0); 

INSERT INTO fait(idEspece, idActivite, jour) VALUES 
(1,'Sortie_enclos_matin','Lundi'),
(1,'Sortie_enclos_soir','Lundi'),
(1,'Nourrissage_midi','Lundi'),
(1,'Enrichissement','Lundi'),
(1,'Entretien_cages','Lundi'),
(1,'Sortie_enclos_matin','Mardi'),
(1,'Sortie_enclos_soir','Mardi'),
(1,'Enrichissement','Mardi'),
(1,'Entretien_cages','Mardi'),
(1,'Sortie_enclos_matin','Mercredi'),
(1,'Sortie_enclos_soir','Mercredi'),
(1,'Nourrissage_midi','Mercredi'),
(1,'Enrichissement','Mercredi'),
(1,'Entretien_cages','Mercredi'),
(1,'Sortie_enclos_matin','Jeudi'),
(1,'Sortie_enclos_soir','Jeudi'),
(1,'Enrichissement','Jeudi'),
(1,'Entretien_cages','Jeudi'),
(1,'Sortie_enclos_matin','Vendredi'), 
(1,'Sortie_enclos_soir','Vendredi'),
(1,'Nourrissage_midi','Vendredi'),
(1,'Enrichissement','Vendredi'),
(1,'Entretien_cages','Vendredi'),
(1,'Sortie_enclos_matin','Samedi'),
(1,'Sortie_enclos_soir','Samedi'),
(1,'Enrichissement','Samedi'),
(1,'Entretien_cages','Samedi'),
(1,'Sortie_enclos_matin','Dimanche'),
(1,'Sortie_enclos_soir','Dimanche'),
(1,'Nourrissage_midi','Dimanche'),
(1,'Enrichissement','Dimanche'),
(1,'Entretien_cages','Dimanche'),

(2,'Sortie_enclos_matin','Lundi'),
(2,'Sortie_enclos_soir','Lundi'),
(2,'Nourrissage_midi','Lundi'),
(2,'Enrichissement','Lundi'),
(2,'Sortie_enclos_matin','Mardi'),
(2,'Sortie_enclos_soir','Mardi'),
(2,'Nourrissage_midi','Mardi'),
(2,'Enrichissement','Mardi'),
(2,'Entretien_cages','Mardi'),
(2,'Sortie_enclos_matin','Mercredi'),
(2,'Sortie_enclos_soir','Mercredi'),
(2,'Enrichissement','Mercredi'),
(2,'Sortie_enclos_matin','Jeudi'),
(2,'Sortie_enclos_soir','Jeudi'),
(2,'Nourrissage_midi','Jeudi'),
(2,'Enrichissement','Jeudi'),
(2,'Entretien_cages','Jeudi'),
(2,'Sortie_enclos_matin','Vendredi'),
(2,'Sortie_enclos_soir','Vendredi'),
(2,'Nourrissage_midi','Vendredi'),
(2,'Enrichissement','Vendredi'),
(2,'Sortie_enclos_matin','Samedi'),
(2,'Sortie_enclos_soir','Samedi'),
(2,'Enrichissement','Samedi'),
(2,'Sortie_enclos_matin','Dimanche'),
(2,'Sortie_enclos_soir','Dimanche'),
(2,'Nourrissage_midi','Dimanche'),
(2,'Enrichissement','Dimanche'),
(2,'Entretien_cages','Dimanche'),

(3,'Sortie_enclos_matin','Lundi'),
(3,'Sortie_enclos_soir','Lundi'),
(3,'Nourrissage_matin','Lundi'),
(3,'Nourrissage_soir','Lundi'),
(3,'Enrichissement','Lundi'),
(3,'Sortie_enclos_matin','Mardi'),
(3,'Sortie_enclos_soir','Mardi'),
(3,'Nourrissage_matin','Mardi'),
(3,'Nourrissage_soir','Mardi'),
(3,'Entretien_cages','Mardi'),
(3,'Sortie_enclos_matin','Mercredi'),
(3,'Sortie_enclos_soir','Mercredi'),
(3,'Nourrissage_matin','Mercredi'),
(3,'Nourrissage_soir','Mercredi'),
(3,'Enrichissement','Mercredi'),
(3,'Sortie_enclos_matin','Jeudi'),
(3,'Sortie_enclos_soir','Jeudi'),
(3,'Nourrissage_matin','Jeudi'),
(3,'Nourrissage_soir','Jeudi'),
(3,'Entretien_cages','Jeudi'),
(3,'Sortie_enclos_matin','Vendredi'),
(3,'Sortie_enclos_soir','Vendredi'),
(3,'Nourrissage_matin','Vendredi'),
(3,'Nourrissage_soir','Vendredi'),
(3,'Enrichissement','Vendredi'),
(3,'Sortie_enclos_matin','Samedi'),
(3,'Sortie_enclos_soir','Samedi'),
(3,'Nourrissage_matin','Samedi'),
(3,'Nourrissage_soir','Samedi'),
(3,'Sortie_enclos_matin','Dimanche'),
(3,'Sortie_enclos_soir','Dimanche'),
(3,'Nourrissage_matin','Dimanche'),
(3,'Nourrissage_soir','Dimanche'),
(3,'Entretien_cages','Dimanche'),

(4,'Sortie_enclos_matin','Lundi'),
(4,'Sortie_enclos_soir','Lundi'),
(4,'Nourrissage_matin','Lundi'),
(4,'Nourrissage_soir','Lundi'),
(4,'Enrichissement','Lundi'),
(4,'Sortie_enclos_matin','Mardi'),
(4,'Sortie_enclos_soir','Mardi'),
(4,'Nourrissage_matin','Mardi'),
(4,'Nourrissage_soir','Mardi'),
(4,'Entretien_cages','Mardi'),
(4,'Sortie_enclos_matin','Mercredi'),
(4,'Sortie_enclos_soir','Mercredi'),
(4,'Nourrissage_matin','Mercredi'),
(4,'Nourrissage_soir','Mercredi'),
(4,'Enrichissement','Mercredi'),
(4,'Sortie_enclos_matin','Jeudi'),
(4,'Sortie_enclos_soir','Jeudi'),
(4,'Nourrissage_matin','Jeudi'),
(4,'Nourrissage_soir','Jeudi'),
(4,'Entretien_cages','Jeudi'),
(4,'Sortie_enclos_matin','Vendredi'),
(4,'Sortie_enclos_soir','Vendredi'),
(4,'Nourrissage_matin','Vendredi'),
(4,'Nourrissage_soir','Vendredi'),
(4,'Enrichissement','Vendredi'),
(4,'Sortie_enclos_matin','Samedi'),
(4,'Sortie_enclos_soir','Samedi'),
(4,'Nourrissage_matin','Samedi'),
(4,'Nourrissage_soir','Samedi'),
(4,'Sortie_enclos_matin','Dimanche'),
(4,'Sortie_enclos_soir','Dimanche'),
(4,'Nourrissage_matin','Dimanche'),
(4,'Nourrissage_soir','Dimanche'),
(4,'Entretien_cages','Dimanche'),

(5,'Sortie_enclos_matin','Lundi'),
(5,'Sortie_enclos_soir','Lundi'),
(5,'Nourrissage_midi','Lundi'),
(5,'Enrichissement','Lundi'),
(5,'Entretien_cages','Lundi'),
(5,'Sortie_enclos_matin','Mardi'),
(5,'Sortie_enclos_soir','Mardi'),
(5,'Nourrissage_midi','Mardi'),
(5,'Enrichissement','Mardi'),
(5,'Sortie_enclos_matin','Mercredi'),
(5,'Sortie_enclos_soir','Mercredi'),
(5,'Nourrissage_midi','Mercredi'),
(5,'Enrichissement','Mercredi'),
(5,'Entretien_cages','Mercredi'),
(5,'Sortie_enclos_matin','Jeudi'),
(5,'Sortie_enclos_soir','Jeudi'),
(5,'Nourrissage_midi','Jeudi'),
(5,'Enrichissement','Jeudi'),
(5,'Sortie_enclos_matin','Vendredi'),
(5,'Sortie_enclos_soir','Vendredi'),
(5,'Nourrissage_midi','Vendredi'),
(5,'Enrichissement','Vendredi'),
(5,'Entretien_cages','Vendredi'),
(5,'Sortie_enclos_matin','Samedi'),
(5,'Sortie_enclos_soir','Samedi'),
(5,'Nourrissage_midi','Samedi'),
(5,'Enrichissement','Samedi'),
(5,'Sortie_enclos_matin','Dimanche'),
(5,'Sortie_enclos_soir','Dimanche'),
(5,'Nourrissage_midi','Dimanche'),
(5,'Enrichissement','Dimanche'),
(5,'Entretien_cages','Dimanche'),

(6,'Sortie_enclos_matin','Lundi'),
(6,'Sortie_enclos_soir','Lundi'),
(6,'Nourrissage_midi','Lundi'),
(6,'Enrichissement','Lundi'),
(6,'Entretien_cages','Lundi'),
(6,'Sortie_enclos_matin','Mardi'),
(6,'Sortie_enclos_soir','Mardi'),
(6,'Enrichissement','Mardi'),
(6,'Sortie_enclos_matin','Mercredi'),
(6,'Sortie_enclos_soir','Mercredi'),
(6,'Nourrissage_midi','Mercredi'),
(6,'Enrichissement','Mercredi'),
(6,'Entretien_cages','Mercredi'),
(6,'Sortie_enclos_matin','Jeudi'),
(6,'Sortie_enclos_soir','Jeudi'),
(6,'Enrichissement','Jeudi'),
(6,'Sortie_enclos_matin','Vendredi'),
(6,'Sortie_enclos_soir','Vendredi'),
(6,'Nourrissage_midi','Vendredi'),
(6,'Enrichissement','Vendredi'),
(6,'Entretien_cages','Vendredi'),
(6,'Sortie_enclos_matin','Samedi'),
(6,'Sortie_enclos_soir','Samedi'),
(6,'Enrichissement','Samedi'),
(6,'Sortie_enclos_matin','Dimanche'),
(6,'Sortie_enclos_soir','Dimanche'),
(6,'Nourrissage_midi','Dimanche'),
(6,'Enrichissement','Dimanche'),
(6,'Entretien_cages','Dimanche'),

(7,'Sortie_enclos_matin','Lundi'),
(7,'Sortie_enclos_soir','Lundi'),
(7,'Nourrissage_midi','Lundi'),
(7,'Enrichissement','Lundi'),
(7,'Sortie_enclos_matin','Mardi'),
(7,'Sortie_enclos_soir','Mardi'),
(7,'Enrichissement','Mardi'),
(7,'Entretien_cages','Mardi'),
(7,'Sortie_enclos_matin','Mercredi'),
(7,'Sortie_enclos_soir','Mercredi'),
(7,'Nourrissage_midi','Mercredi'),
(7,'Enrichissement','Mercredi'),
(7,'Sortie_enclos_matin','Jeudi'),
(7,'Sortie_enclos_soir','Jeudi'),
(7,'Enrichissement','Jeudi'),
(7,'Entretien_cages','Jeudi'),
(7,'Sortie_enclos_matin','Vendredi'),
(7,'Sortie_enclos_soir','Vendredi'),
(7,'Nourrissage_midi','Vendredi'),
(7,'Enrichissement','Vendredi'),
(7,'Sortie_enclos_matin','Samedi'),
(7,'Sortie_enclos_soir','Samedi'),
(7,'Enrichissement','Samedi'),
(7,'Sortie_enclos_matin','Dimanche'),
(7,'Sortie_enclos_soir','Dimanche'),
(7,'Nourrissage_midi','Dimanche'),
(7,'Enrichissement','Dimanche'),
(7,'Entretien_cages','Dimanche'),

(8,'Sortie_enclos_matin','Lundi'),
(8,'Sortie_enclos_soir','Lundi'),
(8,'Nourrissage_matin','Lundi'),
(8,'Nourrissage_midi','Lundi'),
(8,'Enrichissement','Lundi'),
(8,'Sortie_enclos_matin','Mardi'),
(8,'Sortie_enclos_soir','Mardi'),
(8,'Nourrissage_matin','Mardi'),
(8,'Nourrissage_midi','Mardi'),
(8,'Entretien_cages','Mardi'),
(8,'Sortie_enclos_matin','Mercredi'),
(8,'Sortie_enclos_soir','Mercredi'),
(8,'Nourrissage_matin','Mercredi'),
(8,'Nourrissage_midi','Mercredi'),
(8,'Enrichissement','Mercredi'),
(8,'Sortie_enclos_matin','Jeudi'),
(8,'Sortie_enclos_soir','Jeudi'),
(8,'Nourrissage_matin','Jeudi'),
(8,'Nourrissage_midi','Jeudi'),
(8,'Entretien_cages','Jeudi'),
(8,'Sortie_enclos_matin','Vendredi'),
(8,'Sortie_enclos_soir','Vendredi'),
(8,'Nourrissage_matin','Vendredi'),
(8,'Nourrissage_midi','Vendredi'),
(8,'Enrichissement','Vendredi'),
(8,'Sortie_enclos_matin','Samedi'),
(8,'Sortie_enclos_soir','Samedi'),
(8,'Nourrissage_matin','Samedi'),
(8,'Nourrissage_midi','Samedi'),
(8,'Sortie_enclos_matin','Dimanche'),
(8,'Sortie_enclos_soir','Dimanche'),
(8,'Nourrissage_matin','Dimanche'),
(8,'Nourrissage_midi','Dimanche'),
(8,'Entretien_cages','Dimanche'),

(9,'Sortie_enclos_matin','Lundi'),
(9,'Sortie_enclos_soir','Lundi'),
(9,'Nourrissage_matin','Lundi'),
(9,'Nourrissage_soir','Lundi'),
(9,'Enrichissement','Lundi'),
(9,'Sortie_enclos_matin','Mardi'),
(9,'Sortie_enclos_soir','Mardi'),
(9,'Nourrissage_matin','Mardi'),
(9,'Nourrissage_soir','Mardi'),
(9,'Entretien_cages','Mardi'),
(9,'Sortie_enclos_matin','Mercredi'),
(9,'Sortie_enclos_soir','Mercredi'),
(9,'Nourrissage_matin','Mercredi'),
(9,'Nourrissage_soir','Mercredi'),
(9,'Enrichissement','Mercredi'),
(9,'Sortie_enclos_matin','Jeudi'),
(9,'Sortie_enclos_soir','Jeudi'),
(9,'Nourrissage_matin','Jeudi'),
(9,'Nourrissage_soir','Jeudi'),
(9,'Entretien_cages','Jeudi'),
(9,'Sortie_enclos_matin','Vendredi'),
(9,'Sortie_enclos_soir','Vendredi'),
(9,'Nourrissage_matin','Vendredi'),
(9,'Nourrissage_soir','Vendredi'),
(9,'Enrichissement','Vendredi'),
(9,'Sortie_enclos_matin','Samedi'),
(9,'Sortie_enclos_soir','Samedi'),
(9,'Nourrissage_matin','Samedi'),
(9,'Nourrissage_soir','Samedi'),
(9,'Sortie_enclos_matin','Dimanche'),
(9,'Sortie_enclos_soir','Dimanche'),
(9,'Nourrissage_matin','Dimanche'),
(9,'Nourrissage_soir','Dimanche'),
(9,'Entretien_cages','Dimanche'),

(10,'Sortie_enclos_matin','Lundi'),
(10,'Sortie_enclos_soir','Lundi'),
(10,'Nourrissage_matin','Lundi'),
(10,'Nourrissage_soir','Lundi'),
(10,'Enrichissement','Lundi'),
(10,'Sortie_enclos_matin','Mardi'),
(10,'Sortie_enclos_soir','Mardi'),
(10,'Nourrissage_matin','Mardi'),
(10,'Nourrissage_soir','Mardi'),
(10,'Entretien_cages','Mardi'),
(10,'Sortie_enclos_matin','Mercredi'),
(10,'Sortie_enclos_soir','Mercredi'),
(10,'Nourrissage_matin','Mercredi'),
(10,'Nourrissage_soir','Mercredi'),
(10,'Enrichissement','Mercredi'),
(10,'Sortie_enclos_matin','Jeudi'),
(10,'Sortie_enclos_soir','Jeudi'),
(10,'Nourrissage_matin','Jeudi'),
(10,'Nourrissage_soir','Jeudi'),
(10,'Entretien_cages','Jeudi'),
(10,'Sortie_enclos_matin','Vendredi'),
(10,'Sortie_enclos_soir','Vendredi'),
(10,'Nourrissage_matin','Vendredi'),
(10,'Nourrissage_soir','Vendredi'),
(10,'Enrichissement','Vendredi'),
(10,'Sortie_enclos_matin','Samedi'),
(10,'Sortie_enclos_soir','Samedi'),
(10,'Nourrissage_matin','Samedi'),
(10,'Nourrissage_soir','Samedi'),
(10,'Sortie_enclos_matin','Dimanche'),
(10,'Sortie_enclos_soir','Dimanche'),
(10,'Nourrissage_matin','Dimanche'),
(10,'Nourrissage_soir','Dimanche'),
(10,'Entretien_cages','Dimanche'),

(11,'Sortie_enclos_matin','Lundi'),
(11,'Sortie_enclos_soir','Lundi'),
(11,'Nourrissage_matin','Lundi'),
(11,'Enrichissement','Lundi'),
(11,'Sortie_enclos_matin','Mardi'),
(11,'Sortie_enclos_soir','Mardi'),
(11,'Nourrissage_matin','Mardi'),
(11,'Entretien_cages','Mardi'),
(11,'Sortie_enclos_matin','Mercredi'),
(11,'Sortie_enclos_soir','Mercredi'),
(11,'Nourrissage_matin','Mercredi'),
(11,'Enrichissement','Mercredi'),
(11,'Sortie_enclos_matin','Jeudi'),
(11,'Sortie_enclos_soir','Jeudi'),
(11,'Nourrissage_matin','Jeudi'),
(11,'Entretien_cages','Jeudi'),
(11,'Sortie_enclos_matin','Vendredi'),
(11,'Sortie_enclos_soir','Vendredi'),
(11,'Nourrissage_matin','Vendredi'),
(11,'Enrichissement','Vendredi'),
(11,'Sortie_enclos_matin','Samedi'),
(11,'Sortie_enclos_soir','Samedi'),
(11,'Nourrissage_matin','Samedi'),
(11,'Sortie_enclos_matin','Dimanche'),
(11,'Sortie_enclos_soir','Dimanche'),
(11,'Nourrissage_matin','Dimanche'),
(11,'Entretien_cages','Dimanche'),

(12,'Sortie_enclos_matin','Lundi'),
(12,'Sortie_enclos_soir','Lundi'),
(12,'Nourrissage_matin','Lundi'),
(12,'Enrichissement','Lundi'),
(12,'Sortie_enclos_matin','Mardi'),
(12,'Sortie_enclos_soir','Mardi'),
(12,'Nourrissage_matin','Mardi'),
(12,'Entretien_cages','Mardi'),
(12,'Sortie_enclos_matin','Mercredi'),
(12,'Sortie_enclos_soir','Mercredi'),
(12,'Nourrissage_matin','Mercredi'),
(12,'Enrichissement','Mercredi'),
(12,'Sortie_enclos_matin','Jeudi'),
(12,'Sortie_enclos_soir','Jeudi'),
(12,'Nourrissage_matin','Jeudi'),
(12,'Entretien_cages','Jeudi'),
(12,'Sortie_enclos_matin','Vendredi'),
(12,'Sortie_enclos_soir','Vendredi'),
(12,'Nourrissage_matin','Vendredi'),
(12,'Enrichissement','Vendredi'),
(12,'Sortie_enclos_matin','Samedi'),
(12,'Sortie_enclos_soir','Samedi'),
(12,'Nourrissage_matin','Samedi'),
(12,'Sortie_enclos_matin','Dimanche'),
(12,'Sortie_enclos_soir','Dimanche'),
(12,'Nourrissage_matin','Dimanche'),
(12,'Entretien_cages','Dimanche'),

(13,'Sortie_enclos_matin','Lundi'),
(13,'Sortie_enclos_soir','Lundi'),
(13,'Nourrissage_matin','Lundi'),
(13,'Enrichissement','Lundi'),
(13,'Sortie_enclos_matin','Mardi'),
(13,'Sortie_enclos_soir','Mardi'),
(13,'Nourrissage_matin','Mardi'),
(13,'Entretien_cages','Mardi'),
(13,'Sortie_enclos_matin','Mercredi'),
(13,'Sortie_enclos_soir','Mercredi'),
(13,'Nourrissage_matin','Mercredi'),
(13,'Enrichissement','Mercredi'),
(13,'Sortie_enclos_matin','Jeudi'),
(13,'Sortie_enclos_soir','Jeudi'),
(13,'Nourrissage_matin','Jeudi'),
(13,'Entretien_cages','Jeudi'),
(13,'Sortie_enclos_matin','Vendredi'),
(13,'Sortie_enclos_soir','Vendredi'),
(13,'Nourrissage_matin','Vendredi'),
(13,'Enrichissement','Vendredi'),
(13,'Sortie_enclos_matin','Samedi'),
(13,'Sortie_enclos_soir','Samedi'),
(13,'Nourrissage_matin','Samedi'),
(13,'Sortie_enclos_matin','Dimanche'),
(13,'Sortie_enclos_soir','Dimanche'),
(13,'Nourrissage_matin','Dimanche'),
(13,'Entretien_cages','Dimanche'),

(14,'Sortie_enclos_matin','Lundi'),
(14,'Sortie_enclos_soir','Lundi'),
(14,'Nourrissage_matin','Lundi'),
(14,'Enrichissement','Lundi'),
(14,'Sortie_enclos_matin','Mardi'),
(14,'Sortie_enclos_soir','Mardi'),
(14,'Nourrissage_matin','Mardi'),
(14,'Entretien_cages','Mardi'),
(14,'Sortie_enclos_matin','Mercredi'),
(14,'Sortie_enclos_soir','Mercredi'),
(14,'Nourrissage_matin','Mercredi'),
(14,'Enrichissement','Mercredi'),
(14,'Sortie_enclos_matin','Jeudi'),
(14,'Sortie_enclos_soir','Jeudi'),
(14,'Nourrissage_matin','Jeudi'),
(14,'Entretien_cages','Jeudi'),
(14,'Sortie_enclos_matin','Vendredi'),
(14,'Sortie_enclos_soir','Vendredi'),
(14,'Nourrissage_matin','Vendredi'),
(14,'Enrichissement','Vendredi'),
(14,'Sortie_enclos_matin','Samedi'),
(14,'Sortie_enclos_soir','Samedi'),
(14,'Nourrissage_matin','Samedi'),
(14,'Sortie_enclos_matin','Dimanche'),
(14,'Sortie_enclos_soir','Dimanche'),
(14,'Nourrissage_matin','Dimanche'),
(14,'Entretien_cages','Dimanche'),

(15,'Sortie_enclos_matin','Lundi'),
(15,'Sortie_enclos_soir','Lundi'),
(15,'Nourrissage_midi','Lundi'),
(15,'Enrichissement','Lundi'),
(15,'Sortie_enclos_matin','Mardi'),
(15,'Sortie_enclos_soir','Mardi'),
(15,'Entretien_cages','Mardi'),
(15,'Sortie_enclos_matin','Mercredi'),
(15,'Sortie_enclos_soir','Mercredi'),
(15,'Nourrissage_midi','Mercredi'),
(15,'Enrichissement','Mercredi'),
(15,'Sortie_enclos_matin','Jeudi'),
(15,'Sortie_enclos_soir','Jeudi'),
(15,'Entretien_cages','Jeudi'),
(15,'Sortie_enclos_matin','Vendredi'),
(15,'Sortie_enclos_soir','Vendredi'),
(15,'Nourrissage_midi','Vendredi'),
(15,'Enrichissement','Vendredi'),
(15,'Sortie_enclos_matin','Samedi'),
(15,'Sortie_enclos_soir','Samedi'),
(15,'Sortie_enclos_matin','Dimanche'),
(15,'Sortie_enclos_soir','Dimanche'),
(15,'Nourrissage_midi','Dimanche'),
(15,'Entretien_cages','Dimanche'),

(16,'Sortie_enclos_matin','Lundi'),
(16,'Sortie_enclos_soir','Lundi'),
(16,'Nourrissage_matin','Lundi'),
(16,'Enrichissement','Lundi'),
(16,'Sortie_enclos_matin','Mardi'),
(16,'Sortie_enclos_soir','Mardi'),
(16,'Nourrissage_matin','Mardi'),
(16,'Entretien_cages','Mardi'),
(16,'Sortie_enclos_matin','Mercredi'),
(16,'Sortie_enclos_soir','Mercredi'),
(16,'Nourrissage_matin','Mercredi'),
(16,'Enrichissement','Mercredi'),
(16,'Sortie_enclos_matin','Jeudi'),
(16,'Sortie_enclos_soir','Jeudi'),
(16,'Nourrissage_matin','Jeudi'),
(16,'Entretien_cages','Jeudi'),
(16,'Sortie_enclos_matin','Vendredi'),
(16,'Sortie_enclos_soir','Vendredi'),
(16,'Nourrissage_matin','Vendredi'),
(16,'Enrichissement','Vendredi'),
(16,'Sortie_enclos_matin','Samedi'),
(16,'Sortie_enclos_soir','Samedi'),
(16,'Nourrissage_matin','Samedi'),
(16,'Sortie_enclos_matin','Dimanche'),
(16,'Sortie_enclos_soir','Dimanche'),
(16,'Nourrissage_matin','Dimanche'),
(16,'Entretien_cages','Dimanche'),

(17,'Sortie_enclos_matin','Lundi'),
(17,'Sortie_enclos_soir','Lundi'),
(17,'Nourrissage_matin','Lundi'),
(17,'Enrichissement','Lundi'),
(17,'Entretien_cages','Lundi'),
(17,'Sortie_enclos_matin','Mardi'),
(17,'Sortie_enclos_soir','Mardi'),
(17,'Nourrissage_matin','Mardi'),
(17,'Sortie_enclos_matin','Mercredi'),
(17,'Sortie_enclos_soir','Mercredi'),
(17,'Nourrissage_matin','Mercredi'),
(17,'Enrichissement','Mercredi'),
(17,'Entretien_cages','Mercredi'),
(17,'Sortie_enclos_matin','Jeudi'),
(17,'Sortie_enclos_soir','Jeudi'),
(17,'Nourrissage_matin','Jeudi'),
(17,'Sortie_enclos_matin','Vendredi'),
(17,'Sortie_enclos_soir','Vendredi'),
(17,'Nourrissage_matin','Vendredi'),
(17,'Enrichissement','Vendredi'),
(17,'Entretien_cages','Vendredi'),
(17,'Sortie_enclos_matin','Samedi'),
(17,'Sortie_enclos_soir','Samedi'),
(17,'Nourrissage_matin','Samedi'),
(17,'Sortie_enclos_matin','Dimanche'),
(17,'Sortie_enclos_soir','Dimanche'),
(17,'Nourrissage_matin','Dimanche'),
(17,'Entretien_cages','Dimanche'),

(18,'Sortie_enclos_matin','Lundi'),
(18,'Sortie_enclos_soir','Lundi'),
(18,'Nourrissage_midi','Lundi'),
(18,'Entretien_cages','Lundi'),
(18,'Sortie_enclos_matin','Mardi'),
(18,'Sortie_enclos_soir','Mardi'),
(18,'Sortie_enclos_matin','Mercredi'),
(18,'Sortie_enclos_soir','Mercredi'),
(18,'Nourrissage_midi','Mercredi'),
(18,'Entretien_cages','Mercredi'),
(18,'Sortie_enclos_matin','Jeudi'),
(18,'Sortie_enclos_soir','Jeudi'),
(18,'Sortie_enclos_matin','Vendredi'),
(18,'Sortie_enclos_soir','Vendredi'),
(18,'Nourrissage_midi','Vendredi'),
(18,'Entretien_cages','Vendredi'),
(18,'Sortie_enclos_matin','Samedi'),
(18,'Sortie_enclos_soir','Samedi'),
(18,'Sortie_enclos_matin','Dimanche'),
(18,'Sortie_enclos_soir','Dimanche'),
(18,'Nourrissage_midi','Dimanche'),
(18,'Entretien_cages','Dimanche'),

(19,'Sortie_enclos_matin','Lundi'),
(19,'Sortie_enclos_soir','Lundi'),
(19,'Nourrissage_midi','Lundi'),
(19,'Entretien_cages','Lundi'),
(19,'Sortie_enclos_matin','Mardi'),
(19,'Sortie_enclos_soir','Mardi'),
(19,'Sortie_enclos_matin','Mercredi'),
(19,'Sortie_enclos_soir','Mercredi'),
(19,'Entretien_cages','Mercredi'),
(19,'Sortie_enclos_matin','Jeudi'),
(19,'Sortie_enclos_soir','Jeudi'),
(19,'Sortie_enclos_matin','Vendredi'),
(19,'Sortie_enclos_soir','Vendredi'),
(19,'Entretien_cages','Vendredi'),
(19,'Sortie_enclos_matin','Samedi'),
(19,'Sortie_enclos_soir','Samedi'),
(19,'Sortie_enclos_matin','Dimanche'),
(19,'Sortie_enclos_soir','Dimanche'),

(20,'Sortie_enclos_matin','Lundi'),
(20,'Sortie_enclos_soir','Lundi'),
(20,'Nourrissage_matin','Lundi'),
(20,'Entretien_cages','Lundi'),
(20,'Sortie_enclos_matin','Mardi'),
(20,'Sortie_enclos_soir','Mardi'),
(20,'Nourrissage_matin','Mardi'),
(20,'Sortie_enclos_matin','Mercredi'),
(20,'Sortie_enclos_soir','Mercredi'),
(20,'Nourrissage_matin','Mercredi'),
(20,'Entretien_cages','Mercredi'),
(20,'Sortie_enclos_matin','Jeudi'),
(20,'Sortie_enclos_soir','Jeudi'),
(20,'Nourrissage_matin','Jeudi'),
(20,'Sortie_enclos_matin','Vendredi'),
(20,'Sortie_enclos_soir','Vendredi'),
(20,'Nourrissage_matin','Vendredi'),
(20,'Entretien_cages','Vendredi'),
(20,'Sortie_enclos_matin','Samedi'),
(20,'Sortie_enclos_soir','Samedi'),
(20,'Nourrissage_matin','Samedi'),
(20,'Sortie_enclos_matin','Dimanche'),
(20,'Sortie_enclos_soir','Dimanche'),
(20,'Nourrissage_matin','Dimanche'),
(20,'Entretien_cages','Dimanche'),

(21,'Sortie_enclos_matin','Lundi'),
(21,'Sortie_enclos_soir','Lundi'),
(21,'Nourrissage_matin','Lundi'),
(21,'Nourrissage_soir','Lundi'),
(21,'Entretien_cages','Lundi'),
(21,'Sortie_enclos_matin','Mardi'),
(21,'Sortie_enclos_soir','Mardi'),
(21,'Nourrissage_matin','Mardi'),
(21,'Nourrissage_soir','Mardi'),
(21,'Sortie_enclos_matin','Mercredi'),
(21,'Sortie_enclos_soir','Mercredi'),
(21,'Nourrissage_matin','Mercredi'),
(21,'Nourrissage_soir','Mercredi'),
(21,'Entretien_cages','Mercredi'),
(21,'Sortie_enclos_matin','Jeudi'),
(21,'Sortie_enclos_soir','Jeudi'),
(21,'Nourrissage_matin','Jeudi'),
(21,'Nourrissage_soir','Jeudi'),
(21,'Sortie_enclos_matin','Vendredi'),
(21,'Sortie_enclos_soir','Vendredi'),
(21,'Nourrissage_matin','Vendredi'),
(21,'Nourrissage_soir','Vendredi'),
(21,'Entretien_cages','Vendredi'),
(21,'Sortie_enclos_matin','Samedi'),
(21,'Sortie_enclos_soir','Samedi'),
(21,'Nourrissage_matin','Samedi'),
(21,'Nourrissage_soir','Samedi'),
(21,'Sortie_enclos_matin','Dimanche'),
(21,'Sortie_enclos_soir','Dimanche'),
(21,'Nourrissage_matin','Dimanche'),
(21,'Nourrissage_soir','Dimanche'),
(21,'Entretien_cages','Dimanche'),

(22,'Sortie_enclos_matin','Lundi'),
(22,'Sortie_enclos_soir','Lundi'),
(22,'Nourrissage_matin','Lundi'),
(22,'Entretien_cages','Lundi'),
(22,'Sortie_enclos_matin','Mardi'),
(22,'Sortie_enclos_soir','Mardi'),
(22,'Nourrissage_matin','Mardi'),
(22,'Sortie_enclos_matin','Mercredi'),
(22,'Sortie_enclos_soir','Mercredi'),
(22,'Nourrissage_matin','Mercredi'),
(22,'Entretien_cages','Mercredi'),
(22,'Sortie_enclos_matin','Jeudi'),
(22,'Sortie_enclos_soir','Jeudi'),
(22,'Nourrissage_matin','Jeudi'),
(22,'Sortie_enclos_matin','Vendredi'),
(22,'Sortie_enclos_soir','Vendredi'),
(22,'Nourrissage_matin','Vendredi'),
(22,'Entretien_cages','Vendredi'),
(22,'Sortie_enclos_matin','Samedi'),
(22,'Sortie_enclos_soir','Samedi'),
(22,'Nourrissage_matin','Samedi'),
(22,'Sortie_enclos_matin','Dimanche'),
(22,'Sortie_enclos_soir','Dimanche'),
(22,'Nourrissage_matin','Dimanche'),
(22,'Entretien_cages','Dimanche'),

(23,'Sortie_enclos_matin','Lundi'),
(23,'Sortie_enclos_soir','Lundi'),
(23,'Nourrissage_matin','Lundi'),
(23,'Entretien_cages','Lundi'),
(23,'Sortie_enclos_matin','Mardi'),
(23,'Sortie_enclos_soir','Mardi'),
(23,'Sortie_enclos_matin','Mercredi'),
(23,'Sortie_enclos_soir','Mercredi'),
(23,'Nourrissage_matin','Mercredi'),
(23,'Entretien_cages','Mercredi'),
(23,'Sortie_enclos_matin','Jeudi'),
(23,'Sortie_enclos_soir','Jeudi'),
(23,'Sortie_enclos_matin','Vendredi'),
(23,'Sortie_enclos_soir','Vendredi'),
(23,'Nourrissage_matin','Vendredi'),
(23,'Entretien_cages','Vendredi'),
(23,'Sortie_enclos_matin','Samedi'),
(23,'Sortie_enclos_soir','Samedi'),
(23,'Sortie_enclos_matin','Dimanche'),
(23,'Sortie_enclos_soir','Dimanche'),
(23,'Nourrissage_matin','Dimanche'),
(23,'Entretien_cages','Dimanche'),

(24,'Sortie_enclos_matin','Lundi'),
(24,'Sortie_enclos_soir','Lundi'),
(24,'Nourrissage_matin','Lundi'),
(24,'Entretien_cages','Lundi'),
(24,'Sortie_enclos_matin','Mardi'),
(24,'Sortie_enclos_soir','Mardi'),
(24,'Nourrissage_matin','Mardi'),
(24,'Sortie_enclos_matin','Mercredi'),
(24,'Sortie_enclos_soir','Mercredi'),
(24,'Nourrissage_matin','Mercredi'),
(24,'Entretien_cages','Mercredi'),
(24,'Sortie_enclos_matin','Jeudi'),
(24,'Sortie_enclos_soir','Jeudi'),
(24,'Nourrissage_matin','Jeudi'),
(24,'Sortie_enclos_matin','Vendredi'),
(24,'Sortie_enclos_soir','Vendredi'),
(24,'Nourrissage_matin','Vendredi'),
(24,'Entretien_cages','Vendredi'),
(24,'Sortie_enclos_matin','Samedi'),
(24,'Sortie_enclos_soir','Samedi'),
(24,'Nourrissage_matin','Samedi'),
(24,'Sortie_enclos_matin','Dimanche'),
(24,'Sortie_enclos_soir','Dimanche'),
(24,'Nourrissage_matin','Dimanche'),
(24,'Entretien_cages','Dimanche'),

(25,'Sortie_enclos_matin','Lundi'),
(25,'Sortie_enclos_soir','Lundi'),
(25,'Nourrissage_matin','Lundi'),
(25,'Entretien_cages','Lundi'),
(25,'Sortie_enclos_matin','Mardi'),
(25,'Sortie_enclos_soir','Mardi'),
(25,'Nourrissage_matin','Mardi'),
(25,'Sortie_enclos_matin','Mercredi'),
(25,'Sortie_enclos_soir','Mercredi'),
(25,'Nourrissage_matin','Mercredi'),
(25,'Entretien_cages','Mercredi'),
(25,'Sortie_enclos_matin','Jeudi'),
(25,'Sortie_enclos_soir','Jeudi'),
(25,'Nourrissage_matin','Jeudi'),
(25,'Sortie_enclos_matin','Vendredi'),
(25,'Sortie_enclos_soir','Vendredi'),
(25,'Nourrissage_matin','Vendredi'),
(25,'Entretien_cages','Vendredi'),
(25,'Sortie_enclos_matin','Samedi'),
(25,'Sortie_enclos_soir','Samedi'),
(25,'Nourrissage_matin','Samedi'),
(25,'Sortie_enclos_matin','Dimanche'),
(25,'Sortie_enclos_soir','Dimanche'),
(25,'Nourrissage_matin','Dimanche'),
(25,'Entretien_cages','Dimanche'),

(26,'Sortie_enclos_matin','Lundi'),
(26,'Sortie_enclos_soir','Lundi'),
(26,'Nourrissage_matin','Lundi'),
(26,'Entretien_cages','Lundi'),
(26,'Sortie_enclos_matin','Mardi'),
(26,'Sortie_enclos_soir','Mardi'),
(26,'Nourrissage_matin','Mardi'),
(26,'Sortie_enclos_matin','Mercredi'),
(26,'Sortie_enclos_soir','Mercredi'),
(26,'Nourrissage_matin','Mercredi'),
(26,'Entretien_cages','Mercredi'),
(26,'Sortie_enclos_matin','Jeudi'),
(26,'Sortie_enclos_soir','Jeudi'),
(26,'Nourrissage_matin','Jeudi'),
(26,'Sortie_enclos_matin','Vendredi'),
(26,'Sortie_enclos_soir','Vendredi'),
(26,'Nourrissage_matin','Vendredi'),
(26,'Entretien_cages','Vendredi'),
(26,'Sortie_enclos_matin','Samedi'),
(26,'Sortie_enclos_soir','Samedi'),
(26,'Nourrissage_matin','Samedi'),
(26,'Sortie_enclos_matin','Dimanche'),
(26,'Sortie_enclos_soir','Dimanche'),
(26,'Nourrissage_matin','Dimanche'),
(26,'Entretien_cages','Dimanche'),

(27,'Sortie_enclos_matin','Lundi'),
(27,'Sortie_enclos_soir','Lundi'),
(27,'Nourrissage_matin','Lundi'),
(27,'Entretien_cages','Lundi'),
(27,'Sortie_enclos_matin','Mardi'),
(27,'Sortie_enclos_soir','Mardi'),
(27,'Nourrissage_matin','Mardi'),
(27,'Sortie_enclos_matin','Mercredi'),
(27,'Sortie_enclos_soir','Mercredi'),
(27,'Nourrissage_matin','Mercredi'),
(27,'Entretien_cages','Mercredi'),
(27,'Sortie_enclos_matin','Jeudi'),
(27,'Sortie_enclos_soir','Jeudi'),
(27,'Nourrissage_matin','Jeudi'),
(27,'Sortie_enclos_matin','Vendredi'),
(27,'Sortie_enclos_soir','Vendredi'),
(27,'Nourrissage_matin','Vendredi'),
(27,'Entretien_cages','Vendredi'),
(27,'Sortie_enclos_matin','Samedi'),
(27,'Sortie_enclos_soir','Samedi'),
(27,'Nourrissage_matin','Samedi'),
(27,'Sortie_enclos_matin','Dimanche'),
(27,'Sortie_enclos_soir','Dimanche'),
(27,'Nourrissage_matin','Dimanche'),
(27,'Entretien_cages','Dimanche'),

(28,'Sortie_enclos_matin','Lundi'),
(28,'Sortie_enclos_soir','Lundi'),
(28,'Nourrissage_matin','Lundi'),
(28,'Entretien_cages','Lundi'),
(28,'Sortie_enclos_matin','Mardi'),
(28,'Sortie_enclos_soir','Mardi'),
(28,'Nourrissage_matin','Mardi'),
(28,'Sortie_enclos_matin','Mercredi'),
(28,'Sortie_enclos_soir','Mercredi'),
(28,'Nourrissage_matin','Mercredi'),
(28,'Entretien_cages','Mercredi'),
(28,'Sortie_enclos_matin','Jeudi'),
(28,'Sortie_enclos_soir','Jeudi'),
(28,'Nourrissage_matin','Jeudi'),
(28,'Sortie_enclos_matin','Vendredi'),
(28,'Sortie_enclos_soir','Vendredi'),
(28,'Nourrissage_matin','Vendredi'),
(28,'Entretien_cages','Vendredi'),
(28,'Sortie_enclos_matin','Samedi'),
(28,'Sortie_enclos_soir','Samedi'),
(28,'Nourrissage_matin','Samedi'),
(28,'Sortie_enclos_matin','Dimanche'),
(28,'Sortie_enclos_soir','Dimanche'),
(28,'Nourrissage_matin','Dimanche'),
(28,'Entretien_cages','Dimanche');


INSERT INTO assigne (numSS1, numSS2, poste) VALUES 
('185057800001240', '185057800001234', 'Responsable'),
('185057800001240', '185057800001244', 'Responsable'),

('185057800001241', '185057800001235', 'Responsable'),
('185057800001241', '185057800001246', 'Responsable'),

('185057800001242', '185057800001243', 'Responsable'),
('185057800001242', '185057800001252', 'Responsable'),

('185057800001243', '185057800001236', 'Responsable'),
('185057800001243', '185057800001250', 'Responsable'),

('185057800001244', '185057800001258', 'Responsable'),
('185057800001244', '185057800001262', 'Responsable'),
('185057800001244', '185057800001245', 'Responsable'),

('185057800001245', '185057800001247', 'Responsable'),

('185057800001248', '185057800001261', 'Responsable'),
('185057800001248', '185057800001255', 'Responsable'),

('185057800001253', '185057800001263', 'Responsable'),
('185057800001253', '185057800001257', 'Responsable'),

('185057800001254', '185057800001259', 'Responsable');

INSERT INTO affecte (idsecteur, numSS) VALUES 
(1, '185057800001234'), 
(1, '185057800001240'), 
(1, '185057800001235'), 

(2, '185057800001236'),  
(2, '185057800001241'), 
(2, '185057800001246'),  

(3, '185057800001237'),  
(3, '185057800001242'), 

(4, '185057800001238'),  
(4, '185057800001243'),  
(4, '185057800001255'),  

(5, '185057800001239'), 
(5, '185057800001244'), 
(5, '185057800001252'), 
(5, '185057800001263'),  

(6, '185057800001245'), 
(6, '185057800001247'),  
(6, '185057800001258'), 
(6, '185057800001260'),  

(7, '185057800001246'),  
(7, '185057800001256'),  

(8, '185057800001249'), 
(8, '185057800001258'), 

(9, '185057800001250'), 

(10, '185057800001251'), 
(10, '185057800001262'),  

(11, '185057800001245'), 
(11, '185057800001247'),  

(12, '185057800001247'),  
(12, '185057800001248'), 

(13, '185057800001257'),  
(13, '185057800001261'),  

(14, '185057800001259'),  
(14, '185057800001255'),  

(15, '185057800001262'),  
(15, '185057800001263'),  

(16, '185057800001245'), 

(17, '185057800001248'), 

(18, '185057800001257'), 
(18, '185057800001253'), 

(19, '185057800001259'),  
(19, '185057800001254'),  

(20, '185057800001261'),  
(20, '185057800001260'); 


INSERT INTO participe (idActivite, idEspece, numSS) VALUES 
('Entretien_cages', 1, '185057800001234'),
('Nourrissage_matin',1, '185057800001234'),
('Sortie_enclos_matin', 1, '185057800001234'),
('Nourrissage_midi', 1, '185057800001234'),
('Enrichissement', 1, '185057800001234'),
('Sortie_enclos_soir',1, '185057800001234'),
('Nourrissage_soir', 1, '185057800001234'),

('Entretien_cages', 1, '185057800001262'),
('Nourrissage_matin',1, '185057800001262'),
('Sortie_enclos_matin', 1, '185057800001262'),
('Nourrissage_midi', 1, '185057800001262'),
('Enrichissement', 1, '185057800001262'),
('Sortie_enclos_soir',1, '185057800001262'),
('Nourrissage_soir', 1, '185057800001262'),

('Entretien_cages', 2, '185057800001235'),
('Nourrissage_matin',2, '185057800001235'),
('Sortie_enclos_matin', 2, '185057800001235'),
('Nourrissage_midi', 2, '185057800001235'),
('Enrichissement',2, '185057800001235'),
('Sortie_enclos_soir',2, '185057800001235'),
('Nourrissage_soir', 2, '185057800001235'),

('Entretien_cages', 3, '185057800001236'),
('Nourrissage_matin',3, '185057800001236'),
('Sortie_enclos_matin', 3, '185057800001236'),
('Nourrissage_midi', 3, '185057800001236'),
('Enrichissement',3, '185057800001236'),
('Sortie_enclos_soir',3, '185057800001236'),
('Nourrissage_soir', 3, '185057800001236'),

('Entretien_cages', 4, '185057800001237'),
('Nourrissage_matin', 4, '185057800001237'),
('Sortie_enclos_matin', 4, '185057800001237'),
('Nourrissage_midi', 4, '185057800001237'),
('Enrichissement', 4, '185057800001237'),
('Sortie_enclos_soir', 4, '185057800001237'),
('Nourrissage_soir', 4, '185057800001237'),

('Entretien_cages', 5, '185057800001238'),
('Nourrissage_matin', 5, '185057800001238'),
('Sortie_enclos_matin', 5, '185057800001238'),
('Nourrissage_midi', 5, '185057800001238'),
('Enrichissement', 5, '185057800001238'),
('Sortie_enclos_soir', 5, '185057800001238'),
('Nourrissage_soir', 5, '185057800001238'),

('Entretien_cages', 6, '185057800001239'),
('Nourrissage_matin', 6, '185057800001239'),
('Sortie_enclos_matin', 6, '185057800001239'),
('Nourrissage_midi', 6, '185057800001239'),
('Enrichissement', 6, '185057800001239'),
('Sortie_enclos_soir', 6, '185057800001239'),
('Nourrissage_soir', 6, '185057800001239'),

('Entretien_cages', 7, '185057800001240'),
('Nourrissage_matin', 7, '185057800001240'),
('Sortie_enclos_matin', 7, '185057800001240'),
('Nourrissage_midi', 7, '185057800001240'),
('Enrichissement', 7, '185057800001240'),
('Sortie_enclos_soir', 7, '185057800001240'),
('Nourrissage_soir', 7, '185057800001240'),

('Entretien_cages', 8, '185057800001241'),
('Nourrissage_matin', 8, '185057800001241'),
('Sortie_enclos_matin', 8, '185057800001241'),
('Nourrissage_midi', 8, '185057800001241'),
('Enrichissement', 8, '185057800001241'),
('Sortie_enclos_soir', 8, '185057800001241'),
('Nourrissage_soir', 8, '185057800001241'),

('Entretien_cages', 9, '185057800001242'),
('Nourrissage_matin', 9, '185057800001242'),
('Sortie_enclos_matin', 9, '185057800001242'),
('Nourrissage_midi', 9, '185057800001242'),
('Enrichissement', 9, '185057800001242'),
('Sortie_enclos_soir', 9, '185057800001242'),
('Nourrissage_soir', 9, '185057800001242'),

('Entretien_cages', 10, '185057800001243'),
('Nourrissage_matin', 10, '185057800001243'),
('Sortie_enclos_matin', 10, '185057800001243'),
('Nourrissage_midi', 10, '185057800001243'),
('Enrichissement', 10, '185057800001243'),
('Sortie_enclos_soir', 10, '185057800001243'),
('Nourrissage_soir', 10, '185057800001243'),

('Entretien_cages', 11, '185057800001244'),
('Nourrissage_matin', 11, '185057800001244'),
('Sortie_enclos_matin', 11, '185057800001244'),
('Nourrissage_midi', 11, '185057800001244'),
('Enrichissement', 11, '185057800001244'),
('Sortie_enclos_soir', 11, '185057800001244'),
('Nourrissage_soir', 11, '185057800001244'),

('Entretien_cages', 11, '185057800001263'),
('Nourrissage_matin', 11, '185057800001263'),
('Sortie_enclos_matin', 11, '185057800001263'),
('Nourrissage_midi', 11, '185057800001263'),
('Enrichissement', 11, '185057800001263'),
('Sortie_enclos_soir', 11, '185057800001263'),
('Nourrissage_soir', 11, '185057800001263'),

('Entretien_cages', 12, '185057800001245'),
('Nourrissage_matin', 12, '185057800001245'),
('Sortie_enclos_matin', 12, '185057800001245'),
('Nourrissage_midi', 12, '185057800001245'),
('Enrichissement', 12, '185057800001245'),
('Sortie_enclos_soir', 12, '185057800001245'),
('Nourrissage_soir', 12, '185057800001245'),

('Entretien_cages', 13, '185057800001246'),
('Nourrissage_matin', 13, '185057800001246'),
('Sortie_enclos_matin', 13, '185057800001246'),
('Nourrissage_midi', 13, '185057800001246'),
('Enrichissement', 13, '185057800001246'),
('Sortie_enclos_soir', 13, '185057800001246'),
('Nourrissage_soir', 13, '185057800001246'),

('Entretien_cages', 14, '185057800001247'),
('Nourrissage_matin', 14, '185057800001247'),
('Sortie_enclos_matin', 14, '185057800001247'),
('Nourrissage_midi', 14, '185057800001247'),
('Enrichissement', 14, '185057800001247'),
('Sortie_enclos_soir', 14, '185057800001247'),
('Nourrissage_soir', 14, '185057800001247'),

('Entretien_cages', 15, '185057800001248'),
('Nourrissage_matin', 15, '185057800001248'),
('Sortie_enclos_matin', 15, '185057800001248'),
('Nourrissage_midi', 15, '185057800001248'),
('Enrichissement', 15, '185057800001248'),
('Sortie_enclos_soir', 15, '185057800001248'),
('Nourrissage_soir', 15, '185057800001248'),

('Entretien_cages', 16, '185057800001249'),
('Nourrissage_matin', 16, '185057800001249'),
('Sortie_enclos_matin', 16, '185057800001249'),
('Nourrissage_midi', 16, '185057800001249'),
('Enrichissement', 16, '185057800001249'),
('Sortie_enclos_soir', 16, '185057800001249'),
('Nourrissage_soir', 16, '185057800001249'),

('Entretien_cages', 17, '185057800001250'),
('Nourrissage_matin', 17, '185057800001250'),
('Sortie_enclos_matin', 17, '185057800001250'),
('Nourrissage_midi', 17, '185057800001250'),
('Enrichissement', 17, '185057800001250'),
('Sortie_enclos_soir', 17, '185057800001250'),
('Nourrissage_soir', 17, '185057800001250'),

('Entretien_cages', 18, '185057800001251'),
('Nourrissage_matin', 18, '185057800001251'),
('Sortie_enclos_matin', 18, '185057800001251'),
('Nourrissage_midi', 18, '185057800001251'),
('Enrichissement', 18, '185057800001251'),
('Sortie_enclos_soir', 18, '185057800001251'),
('Nourrissage_soir', 18, '185057800001251'),

('Entretien_cages', 19, '185057800001252'),
('Nourrissage_matin', 19, '185057800001252'),
('Sortie_enclos_matin', 19, '185057800001252'),
('Nourrissage_midi', 19, '185057800001252'),
('Enrichissement', 19, '185057800001252'),
('Sortie_enclos_soir', 19, '185057800001252'),
('Nourrissage_soir', 19, '185057800001252'),

('Entretien_cages', 20, '185057800001253'),
('Nourrissage_matin', 20, '185057800001253'),
('Sortie_enclos_matin', 20, '185057800001253'),
('Nourrissage_midi', 20, '185057800001253'),
('Enrichissement', 20, '185057800001253'),
('Sortie_enclos_soir', 20, '185057800001253'),
('Nourrissage_soir', 20, '185057800001253'),

('Entretien_cages', 21, '185057800001254'),
('Nourrissage_matin', 21, '185057800001254'),
('Sortie_enclos_matin', 21, '185057800001254'),
('Nourrissage_midi', 21, '185057800001254'),
('Enrichissement', 21, '185057800001254'),
('Sortie_enclos_soir', 21, '185057800001254'),
('Nourrissage_soir', 21, '185057800001254'),

('Entretien_cages', 22, '185057800001255'),
('Nourrissage_matin', 22, '185057800001255'),
('Sortie_enclos_matin', 22, '185057800001255'),
('Nourrissage_midi', 22, '185057800001255'),
('Enrichissement', 22, '185057800001255'),
('Sortie_enclos_soir', 22, '185057800001255'),
('Nourrissage_soir', 22, '185057800001255'),

('Entretien_cages', 23, '185057800001256'),
('Nourrissage_matin', 23, '185057800001256'),
('Sortie_enclos_matin', 23, '185057800001256'),
('Nourrissage_midi', 23, '185057800001256'),
('Enrichissement', 23, '185057800001256'),
('Sortie_enclos_soir', 23, '185057800001256'),
('Nourrissage_soir', 23, '185057800001256'),

('Entretien_cages', 24, '185057800001257'),
('Nourrissage_matin', 24, '185057800001257'),
('Sortie_enclos_matin', 24, '185057800001257'),
('Nourrissage_midi', 24, '185057800001257'),
('Enrichissement', 24, '185057800001257'),
('Sortie_enclos_soir', 24, '185057800001257'),
('Nourrissage_soir', 24, '185057800001257'),

('Entretien_cages', 25, '185057800001258'),
('Nourrissage_matin', 25, '185057800001258'),
('Sortie_enclos_matin', 25, '185057800001258'),
('Nourrissage_midi', 25, '185057800001258'),
('Enrichissement', 25, '185057800001258'),
('Sortie_enclos_soir', 25, '185057800001258'),
('Nourrissage_soir', 25, '185057800001258'),

('Entretien_cages', 26, '185057800001259'),
('Nourrissage_matin', 26, '185057800001259'),
('Sortie_enclos_matin', 26, '185057800001259'),
('Nourrissage_midi', 26, '185057800001259'),
('Enrichissement', 26, '185057800001259'),
('Sortie_enclos_soir', 26, '185057800001259'),
('Nourrissage_soir', 26, '185057800001259'),

('Entretien_cages', 27, '185057800001260'),
('Nourrissage_matin', 27, '185057800001260'),
('Sortie_enclos_matin', 27, '185057800001260'),
('Nourrissage_midi', 27, '185057800001260'),
('Enrichissement', 27, '185057800001260'),
('Sortie_enclos_soir', 27, '185057800001260'),
('Nourrissage_soir', 27, '185057800001260'),

('Entretien_cages', 28, '185057800001261'),
('Nourrissage_matin', 28, '185057800001261'),
('Sortie_enclos_matin', 28, '185057800001261'),
('Nourrissage_midi', 28, '185057800001261'),
('Enrichissement', 28, '185057800001261'),
('Sortie_enclos_soir', 28, '185057800001261'),
('Nourrissage_soir', 28, '185057800001261');

/*PARTIE VUES ET VUES MATÉRIALISÉES */
CREATE MATERIALIZED VIEW cout_total_animal_jour AS
SELECT
    a.idnom,
    a.idEspece,
    ROUND(SUM(c.quantite_journaliere)/1000.0,1) AS cout_nourriture_jour,
    COUNT(DISTINCT f.idActivite) AS nb_activites,
    COUNT(DISTINCT p.numSS) AS nb_employes
FROM animal a
JOIN consomme c ON a.idEspece = c.idEspece
LEFT JOIN fait f ON a.idEspece = f.idEspece
LEFT JOIN participe p ON a.idEspece = p.idEspece
GROUP BY a.idnom, a.idEspece;

CREATE MATERIALIZED VIEW cout_total_animal_semaine AS
SELECT
    a.idnom,
    a.idEspece,
    ROUND((SUM(c.quantite_journaliere) * 7)/1000.0,1) AS cout_nourriture_semaine,
    COUNT(DISTINCT f.idActivite) * 7 AS nb_activites_semaine,
    COUNT(DISTINCT p.numSS) AS nb_employes
FROM animal a
JOIN consomme c ON a.idEspece = c.idEspece
LEFT JOIN fait f ON a.idEspece = f.idEspece
LEFT JOIN participe p ON a.idEspece = p.idEspece
GROUP BY a.idnom, a.idEspece;

-- Les employés ayant effectué le plus et le moins d'activités par jour, par semaine et par mois.

CREATE VIEW activites_par_employe_jour AS
SELECT
    p.numSS,
    e.nom,
    e.prenom,
    f.jour,
    COUNT(DISTINCT p.idActivite) AS nb_activites
FROM participe p
JOIN employe e ON p.numSS = e.numSS
JOIN fait f ON p.idActivite = f.idActivite AND p.idEspece = f.idEspece
GROUP BY p.numSS, e.nom, e.prenom, f.jour;

CREATE MATERIALIZED VIEW employe_max_activites_jour AS
SELECT
    numSS,
    nom,
    prenom,
    jour,
    nb_activites
FROM activites_par_employe_jour
WHERE nb_activites = (
    SELECT MAX(nb_activites)
    FROM activites_par_employe_jour
);

CREATE MATERIALIZED VIEW employe_min_activites_jour AS
SELECT
    numSS,
    nom,
    prenom,
    jour,
    nb_activites
FROM activites_par_employe_jour
WHERE nb_activites = (
    SELECT MIN(nb_activites)
    FROM activites_par_employe_jour
);

-- ========== AJOUT : Employés par semaine ==========
CREATE VIEW activites_par_employe_semaine AS
SELECT
    p.numSS,
    e.nom,
    e.prenom,
    COUNT(DISTINCT p.idActivite) AS nb_activites
FROM participe p
JOIN employe e ON p.numSS = e.numSS
JOIN fait f ON p.idActivite = f.idActivite AND p.idEspece = f.idEspece
GROUP BY p.numSS, e.nom, e.prenom;

CREATE MATERIALIZED VIEW employe_max_activites_semaine AS
SELECT
    numSS,
    nom,
    prenom,
    nb_activites
FROM activites_par_employe_semaine
WHERE nb_activites = (
    SELECT MAX(nb_activites)
    FROM activites_par_employe_semaine
);

CREATE MATERIALIZED VIEW employe_min_activites_semaine AS
SELECT
    numSS,
    nom,
    prenom,
    nb_activites
FROM activites_par_employe_semaine
WHERE nb_activites = (
    SELECT MIN(nb_activites)
    FROM activites_par_employe_semaine
);

-- ========== AJOUT : Employés par mois ==========
CREATE VIEW activites_par_employe_mois AS
SELECT
    p.numSS,
    e.nom,
    e.prenom,
    COUNT(DISTINCT p.idActivite) AS nb_activites
FROM participe p
JOIN employe e ON p.numSS = e.numSS
JOIN fait f ON p.idActivite = f.idActivite AND p.idEspece = f.idEspece
GROUP BY p.numSS, e.nom, e.prenom;

CREATE MATERIALIZED VIEW employe_max_activites_mois AS
SELECT
    numSS,
    nom,
    prenom,
    nb_activites
FROM activites_par_employe_mois
WHERE nb_activites = (
    SELECT MAX(nb_activites)
    FROM activites_par_employe_mois
);

CREATE MATERIALIZED VIEW employe_min_activites_mois AS
SELECT
    numSS,
    nom,
    prenom,
    nb_activites
FROM activites_par_employe_mois
WHERE nb_activites = (
    SELECT MIN(nb_activites)
    FROM activites_par_employe_mois
);
-- ========== FIN AJOUT ==========

CREATE VIEW total_activites_par_employe AS
SELECT
    p.numSS,
    e.nom,
    e.prenom,
    COUNT(DISTINCT p.idActivite) AS total_activites
FROM participe p
JOIN employe e ON p.numSS = e.numSS
GROUP BY p.numSS, e.nom, e.prenom;

CREATE MATERIALIZED VIEW employes_max_activites AS
SELECT
    numSS,
    nom,
    prenom,
    total_activites
FROM total_activites_par_employe
WHERE total_activites = (
    SELECT MAX(total_activites)
    FROM total_activites_par_employe
);

CREATE VIEW employes_min_activites AS
SELECT
    numSS,
    nom,
    prenom,
    total_activites
FROM total_activites_par_employe
WHERE total_activites = (
    SELECT MIN(total_activites)
    FROM total_activites_par_employe
);

-- Les activités les plus récurrentes par espèces, par jour, par semaine et par employé.

CREATE MATERIALIZED VIEW activites_recurrentes_par_espece AS
SELECT
    f.idEspece,
    e.nomE,
    f.idActivite,
    COUNT(*) AS frequence
FROM fait f
JOIN espece e ON f.idEspece = e.idEspece
GROUP BY f.idEspece, e.nomE, f.idActivite
HAVING COUNT(*) = (
    SELECT MAX(freq)
    FROM (
        SELECT idEspece, COUNT(*) AS freq
        FROM fait
        GROUP BY idEspece, idActivite
    ) AS sub
    WHERE sub.idEspece = f.idEspece
);

CREATE MATERIALIZED VIEW activites_recurrentes_par_jour AS
SELECT
    f.jour,
    f.idActivite,
    COUNT(DISTINCT f.idEspece) AS nb_especes
FROM fait f
GROUP BY f.jour, f.idActivite
HAVING COUNT(DISTINCT f.idEspece) = (
    SELECT MAX(cnt)
    FROM (
        SELECT jour, COUNT(DISTINCT idEspece) AS cnt
        FROM fait
        GROUP BY jour, idActivite
    ) AS sub
    WHERE sub.jour = f.jour
);

-- ========== AJOUT : Activités récurrentes par semaine ==========
CREATE MATERIALIZED VIEW activites_recurrentes_par_semaine AS
SELECT
    f.idActivite,
    COUNT(*) AS frequence_semaine
FROM fait f
GROUP BY f.idActivite
HAVING COUNT(*) = (
    SELECT MAX(freq)
    FROM (
        SELECT idActivite, COUNT(*) AS freq
        FROM fait
        GROUP BY idActivite
    ) AS sub
);
-- ========== FIN AJOUT ==========

CREATE MATERIALIZED VIEW activites_recurrentes_par_employe AS
SELECT
    p.numSS,
    e.nom,
    e.prenom,
    p.idActivite,
    COUNT(*) AS frequence
FROM participe p
JOIN employe e ON p.numSS = e.numSS
GROUP BY p.numSS, e.nom, e.prenom, p.idActivite
HAVING COUNT(*) = (
    SELECT MAX(freq)
    FROM (
        SELECT numSS, COUNT(*) AS freq
        FROM participe
        GROUP BY numSS, idActivite
    ) AS sub
    WHERE sub.numSS = p.numSS
);

-- La liste des aliments demandés dans le stock par jour, par semaine et par mois.

CREATE VIEW aliments_necessaires_jour AS
SELECT
    a.nomA,
    SUM(c.quantite_journaliere) AS quantite_jour,
    a.quantite_disponible,
    SUM(c.quantite_journaliere) - a.quantite_disponible AS manque
FROM aliment a
JOIN consomme c ON a.idaliment = c.idaliment
GROUP BY a.nomA, a.quantite_disponible;

CREATE MATERIALIZED VIEW aliments_a_commander_jour AS
SELECT
    a.nomA,
    SUM(c.quantite_journaliere) AS quantite_jour,
    a.quantite_disponible,
    SUM(c.quantite_journaliere) - a.quantite_disponible AS manque
FROM aliment a
JOIN consomme c ON a.idaliment = c.idaliment
GROUP BY a.nomA, a.quantite_disponible
HAVING SUM(c.quantite_journaliere) - a.quantite_disponible > 0;

CREATE MATERIALIZED VIEW aliments_necessaires_semaine AS
SELECT
    a.nomA,
    SUM(c.quantite_journaliere) * 7 AS quantite_semaine,
    a.quantite_disponible,
    (SUM(c.quantite_journaliere) * 7) - a.quantite_disponible AS manque_semaine
FROM aliment a
JOIN consomme c ON a.idaliment = c.idaliment
GROUP BY a.nomA, a.quantite_disponible;

CREATE MATERIALIZED VIEW aliments_necessaires_mois AS
SELECT
    a.nomA,
    SUM(c.quantite_journaliere) * 30 AS quantite_mois,
    a.quantite_disponible,
    (SUM(c.quantite_journaliere) * 30) - a.quantite_disponible AS manque_mois
FROM aliment a
JOIN consomme c ON a.idaliment = c.idaliment
GROUP BY a.nomA, a.quantite_disponible;

-- Rafraîchissement des vues matérialisées

-- Par jour
REFRESH MATERIALIZED VIEW cout_total_animal_jour;
REFRESH MATERIALIZED VIEW aliments_a_commander_jour;
REFRESH MATERIALIZED VIEW employe_max_activites_jour;
REFRESH MATERIALIZED VIEW employe_min_activites_jour;

-- Par semaine
REFRESH MATERIALIZED VIEW cout_total_animal_semaine;
REFRESH MATERIALIZED VIEW aliments_necessaires_semaine;
REFRESH MATERIALIZED VIEW employes_max_activites;
REFRESH MATERIALIZED VIEW employe_max_activites_semaine;
REFRESH MATERIALIZED VIEW employe_min_activites_semaine;
REFRESH MATERIALIZED VIEW activites_recurrentes_par_semaine;

-- Par mois
REFRESH MATERIALIZED VIEW aliments_necessaires_mois;
REFRESH MATERIALIZED VIEW activites_recurrentes_par_espece;
REFRESH MATERIALIZED VIEW activites_recurrentes_par_jour;
REFRESH MATERIALIZED VIEW activites_recurrentes_par_employe;
REFRESH MATERIALIZED VIEW employe_max_activites_mois;
REFRESH MATERIALIZED VIEW employe_min_activites_mois;
