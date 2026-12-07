CREATE DATABASE IF NOT EXISTS projet_sante
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE projet_sante;

CREATE TABLE sexe (
    id INT AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(20) NOT NULL UNIQUE
);
INSERT INTO sexe (libelle) VALUES ('Masculin'), ('Feminin'), ('Autre');

CREATE TABLE role (
    id INT AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(50) NOT NULL UNIQUE
);
INSERT INTO role (libelle) VALUES ('patient'), ('admin');

-- Identite de connexion, commune à tous les types de personnes
CREATE TABLE utilisateur (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(190) NOT NULL UNIQUE,
    mdp VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_utilisateur_role
        FOREIGN KEY (role_id) REFERENCES role(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Profil patient : un patient a toujours un compte
CREATE TABLE patient (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL UNIQUE,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    date_naissance DATE NOT NULL,
    telephone VARCHAR(20),
    adresse TEXT,
    sexe_id INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    INDEX idx_nom_prenom (nom, prenom),
    INDEX idx_telephone (telephone),

    CONSTRAINT fk_patient_utilisateur
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateur(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_patient_sexe
        FOREIGN KEY (sexe_id) REFERENCES sexe(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

USE projet_sante;

-- Compte avec le libelle du rôle (sans le mot de passe)
CREATE OR REPLACE VIEW v_utilisateur AS
SELECT
    u.id,
    u.email,
    u.role_id,
    r.libelle AS role_libelle,
    u.created_at,
    u.updated_at
FROM utilisateur u
JOIN role r ON r.id = u.role_id;

-- Patient complet : profil + sexe + compte
CREATE OR REPLACE VIEW v_patient AS
SELECT
    p.id,
    p.utilisateur_id,
    p.nom,
    p.prenom,
    p.date_naissance,
    p.telephone,
    p.adresse,
    p.sexe_id,
    s.libelle AS sexe_libelle,
    u.email,
    p.created_at,
    p.updated_at
FROM patient p
JOIN sexe s        ON s.id = p.sexe_id
JOIN utilisateur u ON u.id = p.utilisateur_id;

-- 1. Utilisateurs (d'abord, car patient en depend)
/*
admin123
jean123
...
*/
INSERT INTO utilisateur (id, email, mdp, role_id) VALUES
(1, 'admin@gmail.com',  '$2a$12$43WNz.rbn3UH39pCS.QcSemfqSTqxeZr31A1/sVcXe6yDsBSdIw1y', 2),
(2, 'jean@gmail.com',   '$2a$12$9oHfJHCm.bU/I1ISodxFte/9spAg/OjfWcGLygxZytbeZ.UYG2AqO', 1),
(3, 'marie@gmail.com',   '$2a$12$e0GZbXRIu5nPj.7OG3T/A.YANw3ybpDd3jhHDrJB4M0gr/Yfb2HWi', 1),
(4, 'paul@gmail.com',  '$2a$12$pF8DAzkyqf1L1konLiS/BeNtofnRi0d3pTQvE8FoVNnjiQpdGaA6O', 1),
(5, 'sophie@gmail.com', '$2a$12$A58Z.LznjW1TrAVUmaXBZOG/dqAogAP0w2Ue9.WuhlZ0D3ijNNEUK', 1),
(6, 'tojo@gmail.com',   '$2a$12$Hjj48/dUjd64VOBwiJor3u1zbWYEpSPdhxjCw0ObZI.pbuY9XcGoS', 1);

-- 2. Patients (utilisateur_id = id du compte cree au-dessus)
INSERT INTO patient (utilisateur_id, nom, prenom, date_naissance, telephone, adresse, sexe_id) VALUES
(2, 'Rakoto',  'Jean',   '1985-03-12', '0341234567', 'Lot II M 45 bis, Antananarivo',      1),
(3, 'Rasoa',   'Marie',  '1992-07-25', '0339876543', 'Villa Rose, Ambohipo, Antananarivo', 2),
(4, 'Randria', 'Paul',   '1978-11-03', '0324567890', 'Lot 12, Toamasina',                  1),
(5, 'Andria',  'Sophie', '2001-05-18', '0345678901', 'Rue des Roses, Fianarantsoa',        2),
(6, 'Ravelo',  'Tojo',   '1965-01-30', '0387654321', 'Lot 8, Antsirabe',                   1);