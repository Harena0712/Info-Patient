INSERT INTO role (libelle) VALUES
('patient'),
('medecin');

INSERT INTO patient (nom, prenom, sexe, date_naissance, lieu_naissance, nationalite) VALUES
('Rakotoson', 'Rakoto', 'M', '2012-12-12', 'Manakara', 'Malagasy'),
('Rabe', 'Hanta', 'F', '1998-03-14', 'Antananarivo', 'Malagasy'),
('Randrianarivelo', 'Tiana', 'M', '1985-07-22', 'Fianarantsoa', 'Malagasy'),
('Rasoamanana', 'Voahangy', 'F', '1972-11-05', 'Toamasina', 'Malagasy'),
('Andriamanana', 'Mamy', 'M', '2005-01-30', 'Mahajanga', 'Malagasy'),
('Razafindrakoto', 'Lalaina', 'F', '1990-09-18', 'Antsirabe', 'Malagasy'),
('Ratsimbazafy', 'Fidy', 'M', '1963-04-09', 'Toliara', 'Malagasy'),
('Rakotomalala', 'Njaka', 'M', '2001-06-25', 'Manakara', 'Malagasy'),
('Ravelonarivo', 'Soa', 'F', '2010-02-11', 'Antananarivo', 'Malagasy'),
('Dupont', 'Claire', 'F', '1980-12-03', 'Lyon', 'Française'),
('Abdallah', 'Ali', 'M', '1995-08-27', 'Moroni', 'Comorien');

INSERT INTO utilisateur (username, password, id_role, id_patient) VALUES
-- Médecins
('Dr.Randria',     '1234', 2, NULL),
('Dr.Rasolofo',    '1234', 2, NULL),
('Dr.ndrianjafy', '1234', 2, NULL),
-- Patients
('Rakoto',   '1234', 1, 1),
('hanta',    '1234', 1, 2),
('tiana',    '1234', 1, 3),
('voahangy', '1234', 1, 4),
('mamy',     '1234', 1, 5),
('lalaina',  '1234', 1, 6),
('fidy',     '1234', 1, 7),
('njaka',    '1234', 1, 8),
('soa',      '1234', 1, 9),
('claire',   '1234', 1, 10),
('ali',      '1234', 1, 11);

INSERT INTO emplacement (libelle) VALUES
('Cabinet 1'), ('Cabinet 2'), ('Urgences');

INSERT INTO medicament (libelle) VALUES
('Paracétamol 500 mg'), ('Amoxicilline 500 mg'), ('Ibuprofène 400 mg'), ('Vitamine C');

