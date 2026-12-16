CREATE TABLE personnes_mysql (
    id INT AUTO_INCREMENT PRIMARY KEY,
    genre ENUM('M','F') NOT NULL,
    fms VARCHAR(50),
    libelle VARCHAR(150) NOT NULL,
    adresse VARCHAR(255),
    categorie VARCHAR(100)
);

INSERT INTO personnes_mysql (genre, fms, libelle, adresse, categorie) VALUES
('M', 'FMS-001', 'Rakoto Jean',        'Lot II M 45 Antananarivo', 'Particulier'),
('M', 'FMS-002', 'Rakot Jean',         'Lot II M 45 Antananarivo', 'Particulier'),
('F', 'FMS-003', 'Rasoa Marie',        'Villa Rose Ambohipo',      'Particulier'),
('M', 'FMS-004', 'Randria Paul',       'Rue des Roses Analakely',  'Entreprise'),
('F', 'FMS-005', 'Rasoanaivo Hanta',   'Lot 12 Itaosy',            'Particulier'),
('M', 'FMS-006', 'Rakotomalala Alain', 'Bât B Ankadifotsy',        'Particulier'),
('M', 'FMS-007', 'Rakotomalala Alin',  'Bât B Ankadifotsy',        'Particulier'),
('F', 'FMS-008', 'Razafy Naina',       'Lot 08 Ivato',             'Entreprise'),
('M', 'FMS-009', 'Andriamana Patrick', 'Rue Ratsimandrava',        'Particulier'),
('F', 'FMS-010', 'Rasoamalala Lalao',  'Lot 33 Mahamasina',        'Particulier');



CREATE TABLE personnes_pg (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100),
    societe VARCHAR(150),
    date_naissance DATE,
    lieu_naissance VARCHAR(100)
);

INSERT INTO personnes_pg (nom, prenom, societe, date_naissance, lieu_naissance) VALUES
('RAKOTO',     'Jean',    NULL,                 '1985-03-12', 'Antananarivo'),
('RAKOT',      'Jean',    NULL,                 '1985-03-12', 'Antananarivo'),
('RASOA',      'Marie',   NULL,                 '1990-07-22', 'Ambohipo'),
('RANDRIA',    'Paul',    'SARL Randria & Co',  '1978-11-05', 'Analakely'),
('RASOANAIVO', 'Hanta',   NULL,                 '1992-01-30', 'Itaosy'),
('RAKOTOMALALA','Alain',  NULL,                 '1988-06-15', 'Ankadifotsy'),
('RAKOTOMALALA','Alin',   NULL,                 '1988-06-15', 'Ankadifotsy'),
('RAZAFY',     'Naina',   'Razafy SARL',        '1995-09-10', 'Ivato'),
('ANDRIAMANA', 'Patrick', NULL,                 '1980-04-18', 'Antananarivo'),
('RASOAMALALA','Lalao',   NULL,                 '1993-12-01', 'Mahamasina');