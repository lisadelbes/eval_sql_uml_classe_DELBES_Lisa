-- 1.1 - Structures

CREATE DATABASE books CHARSET utf8mb4;
USE books;

CREATE TABLE users (
id_users INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
firstname VARCHAR(50) NOT NULL,
lastname VARCHAR(50) NOT NULL,
email VARCHAR(50) UNIQUE NOT NULL,
`password` VARCHAR(100) NOT NULL,
CONSTRAINT CHK_Firstname CHECK (LENGTH(firstname) > 1),
CONSTRAINT CHK_Lastname CHECK (LENGTH(lastname) > 1)
);

CREATE TABLE category (
id_category INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
`name` VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE book (
id_book INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
title  VARCHAR(50) NOT NULL,
`description` TEXT NOT NULL,
publication_date DATE NOT NULL,
author VARCHAR(50) NOT NULL,
id_users INT,
id_category INT,
CONSTRAINT CHK_Title CHECK (LENGTH(title) > 2),
CONSTRAINT CHK_Description check (LENGTH(description) > 0 AND LENGTH(description) < 501),
CONSTRAINT fk_users FOREIGN KEY(id_users) REFERENCES users(id_users),
CONSTRAINT fk_category FOREIGN KEY(id_category) REFERENCES category(id_category)
);


-- 1.2 - Mises à jour
INSERT INTO category (`name`)
    VALUES ('Roman'), ('SF'), ('fantastique'),('biopic'),('thriller');
    
INSERT INTO book (title, description, publication_date, author, id_category)
    VALUES ('Les Brumes de Valoria', 'Une jeune magicienne découvre un ancien pouvoir enfoui sous les montagnes de Valoria.', '2012-03-15', 'Élodie Mercier',1),
	('Le Code des Étoiles', 'Un astrophysicien déchiffre un message venu du cosmos annonçant un destin collectif.', '2018-09-21', 'Nicolas Verneuil',2),
	('La Cité des Songes', 'Dans une métropole où les rêves deviennent réalité, un détective enquête sur des disparitions mystérieuses.', '2020-06-12', 'Camille Duret',2),
	('Chroniques d’Auralis', 'Une saga d’aventures et de batailles épiques dans un royaume déchiré par la magie et la politique.', '2015-10-01', 'Julien Rochefort',3),
	('Les Jardins de Cendre', 'Un drame poétique sur la reconstruction d’une ville après un incendie dévastateur.', '2011-04-19', 'Sophie Almeras',3),
	('L’Ombre du Phare', 'Un thriller maritime où un journaliste découvre un secret enfoui sur une île battue par les vents.', '2019-02-08', 'Maxime Dorval',5),
	('Fragments du Silence', 'Un recueil de récits intimes sur la mémoire, la perte et la beauté des instants suspendus.', '2016-07-27', 'Claire Danel',4),
	('Le Dernier Hiver du Monde', 'Un roman post-apocalyptique où la glace engloutit la Terre et la mémoire des hommes.', '2022-12-02', 'Adrien Lemoine',1),
	('Les Héritiers de la Lune', 'Une fresque de science-fantasy où des clans lunaires s’affrontent pour la survie de leur civilisation.', '2017-05-18', 'Lina Carrel',2),
	('L’Architecte des Brumes', 'Un homme façonne des illusions tangibles et perd la frontière entre art et réalité.', '2021-03-30', 'Pauline Grasset',4),
	('Sous la Surface', 'Un plongeur découvre une cité engloutie et un mystère vieux de mille ans.', '2013-08-14', 'Bastien Courval',2),
	('Les Chroniques de l’Aube', 'Une série d’aventures initiatiques suivant un héros révolté contre les dieux anciens.', '2010-01-22', 'Léa Vasseur',5),
	('Nébuleuse 41', 'Un équipage spatial affronte la disparition du temps au bord d’une étoile mourante.', '2024-05-09', 'Hugo Ferrand',3),
	('L’Encre et le Sable', 'Une autrice en quête d’inspiration découvre un manuscrit qui réécrit sa propre vie.', '2018-11-03', 'Amandine Roux',4),
	('Les Portes du Vent', 'Un conte initiatique sur un enfant qui apprend à écouter les voix du monde invisible.', '2009-09-25', 'Théo Lambert',4);

INSERT INTO users (firstname, lastname, email, `password`)
	VALUES('Lisa','Del','lisad@toto.fr','chatdu81'),
    ('Guigui','Gar','guigar@azerty.com','superheros'),
    ('Nico','Kni','NicooooLas@wanodou.fr','azerty1234');
    
UPDATE book SET id_users = 1 WHERE id_book IN (1,2,3,4,5);
UPDATE book SET id_users = 2 WHERE id_book IN (6,7,8,9,10);
UPDATE book SET id_users = 3 WHERE id_book IN (11,12,13,14,15);


-- 1.3 - Création de droits

CREATE USER 'Utilisateur'@'%' IDENTIFIED BY 'toto@1234';
GRANT SELECT ON books . * TO 'Utilisateur'@'%';
GRANT INSERT ON books . users TO 'Utilisateur'@'%';
GRANT INSERT ON books . book TO 'Utilisateur'@'%';

CREATE USER 'Admin'@'%' IDENTIFIED BY 'admin@1234';
GRANT ALL PRIVILEGES ON books . * TO 'Admin'@'%' WITH GRANT OPTION;

FLUSH PRIVILEGES;


-- 1.4 - Consultations

SELECT id_users, firstname, lastname, email FROM users;

SELECT id_book, title, `description`, publication_date FROM book 
	ORDER BY title ASC, publication_date ASC;

SELECT book.id_book, book.title, book.`description`, book.publication_date, book.author, category.`name`
	FROM book INNER JOIN category ON book.id_category = category.id_category;
    
SELECT book.id_book, book.title, book.`description`, book.publication_date, book.author, category.`name`
	FROM category INNER JOIN book ON book.id_category = category.id_category 
    INNER JOIN users ON book.id_users = users.id_users 
    WHERE users.firstname = "Lisa"
    AND users.lastname = "Del" ;
    
-- 1-5 - Procédure 

DELIMITER $$
CREATE PROCEDURE verif_user(
IN new_firstname VARCHAR(50),
IN new_lastname VARCHAR(50),
IN new_email VARCHAR(50),
IN new_password VARCHAR(100)
)
BEGIN
    IF (SELECT u.id FROM users AS u WHERE u.email = new_email) > 0 THEN
        ROLLBACK;
        SIGNAL SQLSTATE '10000' SET MESSAGE_TEXT = 'Le compte existe déja en BDD.';
    END IF;

    IF new_firstname IS NULL OR new_firstname = '' 
		OR new_lastname IS NULL OR new_lastname = ''
		OR new_email IS NULL OR new_email = '' 
		OR new_password IS NULL OR new_password = '' THEN
		ROLLBACK;
		SIGNAL SQLSTATE '10000' SET MESSAGE_TEXT = 'Les champs sont obligatoires.';
    END IF;
    
    INSERT INTO user(firstname,lastname, email, `password`) VALUE (new_firstname, new_lastname, new_email, new_password);
    COMMIT;
END
DELIMITER ;










    


    

    
