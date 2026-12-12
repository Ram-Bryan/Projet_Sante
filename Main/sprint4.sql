USE projet_sante;

INSERT INTO role (libelle) VALUES ('medecin');

CREATE TABLE batiment (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL UNIQUE
);

-- Profil medecin : meme modele que patient (un medecin a toujours un compte)
CREATE TABLE medecin (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id BIGINT NOT NULL UNIQUE,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_medecin_utilisateur
        FOREIGN KEY (utilisateur_id) REFERENCES utilisateur(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE consultation (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    patient_id BIGINT NOT NULL,
    medecin_id BIGINT NOT NULL,
    batiment_id INT NOT NULL,
    date_consultation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tension SMALLINT NOT NULL,
    poids DECIMAL(5,2) NOT NULL,          -- kg
    temperature DECIMAL(4,1) NOT NULL,    -- °C
    bpm SMALLINT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    INDEX idx_consultation_patient_date (patient_id, date_consultation),

    CONSTRAINT fk_consultation_patient
        FOREIGN KEY (patient_id) REFERENCES patient(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_consultation_medecin
        FOREIGN KEY (medecin_id) REFERENCES medecin(id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_consultation_batiment
        FOREIGN KEY (batiment_id) REFERENCES batiment(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE medicament (
    id INT AUTO_INCREMENT PRIMARY KEY,
    libelle VARCHAR(150) NOT NULL UNIQUE,
    description TEXT
);

-- Une ordonnance par consultation (retire UNIQUE si plusieurs sont possibles)
CREATE TABLE ordonnance (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    consultation_id BIGINT NOT NULL UNIQUE,
    date_ordonnance DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ordonnance_consultation
        FOREIGN KEY (consultation_id) REFERENCES consultation(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Table d'association ordonnance <-> medicament, avec la posologie
CREATE TABLE ordonnance_medicament (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    ordonnance_id BIGINT NOT NULL,
    medicament_id INT NOT NULL,
    dose_matin DECIMAL(4,2) NOT NULL DEFAULT 0,
    dose_midi  DECIMAL(4,2) NOT NULL DEFAULT 0,
    dose_soir  DECIMAL(4,2) NOT NULL DEFAULT 0,
    duree_jours SMALLINT NOT NULL,
    instructions VARCHAR(255),            -- ex : "apres le repas"

    UNIQUE KEY uk_ordonnance_medicament (ordonnance_id, medicament_id),
    CONSTRAINT chk_dose_positive CHECK (dose_matin + dose_midi + dose_soir > 0),
    CONSTRAINT chk_duree_positive CHECK (duree_jours > 0),

    CONSTRAINT fk_om_ordonnance
        FOREIGN KEY (ordonnance_id) REFERENCES ordonnance(id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_om_medicament
        FOREIGN KEY (medicament_id) REFERENCES medicament(id)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

INSERT INTO batiment (nom) VALUES
('Batiment A - Medecine generale'),
('Batiment B - Pediatrie'),
('Batiment C - Cardiologie'),
('Batiment D - Urgences'),
('Batiment E - Maternite');

/*rakoto123,....*/
INSERT INTO utilisateur (email, mdp, role_id) VALUES
('rakoto@gmail.com',   '$2a$12$Dv/1DGP6dV6QSbtl3gQQqOa9R97n7lmLqNzgb.bFL4iNzi.FYqWx.', (SELECT id FROM role WHERE libelle = 'medecin')),
('rasoa@gmail.com',    '$2a$12$tVH2WDSkyTofEDgilTo/meYiAmTDCIZwuu8gqLd8vJSqc1vx.TK3.', (SELECT id FROM role WHERE libelle = 'medecin')),
('andria@gmail.com',   '$2a$12$e0GZbXRIu5nPj.7OG3T/A.YANw3ybpDd3jhHDrJB4M0gr/Yfb2HWi'
, (SELECT id FROM role WHERE libelle = 'medecin')),
('randria@gmail.com',  '$2a$12$s2oaacLMHwfLv0kLi5q9HOlTm3/2DgiTg5bywZjeg7yTRwD25/v.W'
, (SELECT id FROM role WHERE libelle = 'medecin')),
('ravelo@gmail.com',   '$2a$12$k2UNy0yaIvH6gywkSKYC9ew7ymi1rzFd.APmZ6HwJhsmkOSQWCdPW'
, (SELECT id FROM role WHERE libelle = 'medecin'));

INSERT INTO medecin (utilisateur_id, nom, prenom) VALUES
(7,  'Rakoto',  'Hery'),
(8,  'Rasoa',   'Voahangy'),
(9,  'Andria',  'Miora'),
(10, 'Randria', 'Tiana'),
(11, 'Ravelo',  'Feno');

INSERT INTO medicament (libelle, description) VALUES
('Paracetamol 500 mg',      'Antalgique et antipyretique, 1 comprime par prise, max 3 g/jour'),
('Ibuprofene 400 mg',       'Anti-inflammatoire non steroïdien, à prendre pendant les repas'),
('Amoxicilline 1 g',        'Antibiotique de la famille des penicillines, traitement 7 jours'),
('Omeprazole 20 mg',        'Inhibiteur de la pompe à protons, 1 gelule le matin à jeun'),
('Metformine 500 mg',       'Antidiabetique oral, à prendre au cours des repas'),
('Amlodipine 5 mg',         'Antihypertenseur (inhibiteur calcique), 1 comprime par jour'),
('Salbutamol spray',        'Bronchodilatateur, 1 à 2 bouffees en cas de crise d''asthme'),
('Aspirine 100 mg',         'Antiagregant plaquettaire, 1 comprime par jour'),
('Fer + acide folique',     'Supplement pour anemie ferriprive, 1 comprime par jour'),
('Vitamine D3 1000 UI',     'Supplement en vitamine D, 1 goutte par jour'),
('Cetirizine 10 mg',        'Antihistaminique, 1 comprime le soir en cas d''allergie'),
('Smecta sachet',           'Antidiarrheique, 1 sachet 3 fois par jour dans un peu d''eau'),
('Doliprane 1000 mg',       'Antalgique, 1 comprime jusqu''à 3 fois par jour'),
('Loratadine 10 mg',        'Antihistaminique non sedatif, 1 comprime par jour'),
('Azithromycine 500 mg',    'Antibiotique macrolide, 1 comprime par jour pendant 3 jours');