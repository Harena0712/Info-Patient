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


USE info_patient;

SET @patient  = 16;
SET @docteur  = (SELECT u.id FROM utilisateur u
                 JOIN role r ON r.id = u.id_role
                 WHERE r.libelle = 'medecin' ORDER BY u.id LIMIT 1);
SET @cabinet1 = (SELECT id FROM emplacement WHERE libelle = 'Cabinet 1');
SET @cabinet2 = (SELECT id FROM emplacement WHERE libelle = 'Cabinet 2');
SET @urgences = (SELECT id FROM emplacement WHERE libelle = 'Urgences');

-- Contrôle : aucune valeur ne doit être NULL
SELECT @patient, @docteur, @cabinet1, @cabinet2, @urgences,
       (SELECT COUNT(*) FROM patient WHERE id = @patient) AS patient_existe;

-- ===== Consultation 1 : fièvre =====
INSERT INTO consultation (id_emplacement, id_docteur, id_patient, date_heure)
VALUES (@urgences, @docteur, @patient, '2026-12-01 09:30:00');
SET @c1 = LAST_INSERT_ID();

INSERT INTO ordonnance (id_consultation, temperature, poids, pulsation, tension_systolique, tension_diastolique)
VALUES (@c1, 38.5, 65.00, 90, 12, 8);
SET @o1 = LAST_INSERT_ID();

INSERT INTO ordonnance_medicament (id_ordonnance, id_medicament, dose_matin, dose_midi, dose_soir, duree_jours) VALUES
(@o1, (SELECT id FROM medicament WHERE libelle = 'Paracétamol 500 mg'), 1, 1, 1, 5),
(@o1, (SELECT id FROM medicament WHERE libelle = 'Vitamine C'),         1, 0, 0, 10);

-- ===== Consultation 2 : suivi =====
INSERT INTO consultation (id_emplacement, id_docteur, id_patient, date_heure)
VALUES (@cabinet1, @docteur, @patient, '2026-12-05 14:15:00');
SET @c2 = LAST_INSERT_ID();

INSERT INTO ordonnance (id_consultation, temperature, poids, pulsation, tension_systolique, tension_diastolique)
VALUES (@c2, 37.2, 64.50, 78, 11, 7);
SET @o2 = LAST_INSERT_ID();

INSERT INTO ordonnance_medicament (id_ordonnance, id_medicament, dose_matin, dose_midi, dose_soir, duree_jours) VALUES
(@o2, (SELECT id FROM medicament WHERE libelle = 'Amoxicilline 500 mg'), 1, 1, 1, 7);

-- ===== Consultation 3 : contrôle =====
INSERT INTO consultation (id_emplacement, id_docteur, id_patient, date_heure)
VALUES (@cabinet2, @docteur, @patient, '2026-12-10 10:00:00');
SET @c3 = LAST_INSERT_ID();

INSERT INTO ordonnance (id_consultation, temperature, poids, pulsation, tension_systolique, tension_diastolique)
VALUES (@c3, 36.8, 64.00, 72, 11, 7);
SET @o3 = LAST_INSERT_ID();

INSERT INTO ordonnance_medicament (id_ordonnance, id_medicament, dose_matin, dose_midi, dose_soir, duree_jours) VALUES
(@o3, (SELECT id FROM medicament WHERE libelle = 'Ibuprofène 400 mg'), 1, 0, 1, 3),
(@o3, (SELECT id FROM medicament WHERE libelle = 'Vitamine C'),        1, 0, 0, 15);