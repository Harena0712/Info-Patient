CREATE DATABASE IF NOT EXISTS info_patient;
USE info_patient;

CREATE TABLE role (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    libelle     VARCHAR(255)
);

CREATE TABLE patient (
    id                  INT PRIMARY KEY AUTO_INCREMENT,
    nom                 VARCHAR(255) NOT NULL,
    prenom              VARCHAR(255) NOT NULL,
    sexe                VARCHAR(255) NOT NULL,
    date_naissance      DATE NOT NULL,
    lieu_naissance      VARCHAR(255) NOT NULL,
    nationalite         VARCHAR(255) NOT NULL
);

CREATE TABLE utilisateur (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    username        VARCHAR(255) NOT NULL,
    password        VARCHAR(255) NOT NULL,
    id_role         INT NOT NULL,
    id_patient      INT NULL UNIQUE,
    CONSTRAINT fk_utilisateur_role FOREIGN KEY (id_role) REFERENCES role(id),
    CONSTRAINT fk_utilisateur_patient FOREIGN KEY (id_patient) REFERENCES patient(id)
);

CREATE TABLE emplacement (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    libelle     VARCHAR(255) NOT NULL
);

CREATE TABLE medicament (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    libelle     VARCHAR(255) NOT NULL
);

CREATE TABLE consultation (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    id_emplacement  INT NOT NULL,
    id_docteur      INT NOT NULL,
    id_patient      INT NOT NULL,
    date_heure      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_consultation_emplacement FOREIGN KEY (id_emplacement) REFERENCES emplacement(id),
    CONSTRAINT fk_consultation_docteur     FOREIGN KEY (id_docteur)     REFERENCES utilisateur(id),
    CONSTRAINT fk_consultation_patient     FOREIGN KEY (id_patient)     REFERENCES patient(id)
);

CREATE TABLE ordonnance (
    id                      INT PRIMARY KEY AUTO_INCREMENT,
    id_consultation         INT NOT NULL UNIQUE,
    temperature             DECIMAL(4,1) NOT NULL,
    poids                   DECIMAL(5,2) NOT NULL,
    pulsation               INT NOT NULL,
    tension_systolique      INT NOT NULL,
    tension_diastolique     INT NOT NULL,
    CONSTRAINT fk_ordonnance_consultation FOREIGN KEY (id_consultation)
        REFERENCES consultation(id) ON DELETE CASCADE,
    CONSTRAINT ck_ordonnance_valeurs CHECK (
        temperature > 0 AND poids > 0 AND pulsation > 0
        AND tension_systolique > 0 AND tension_diastolique > 0
    )
);

CREATE TABLE ordonnance_medicament (
    id                  INT PRIMARY KEY AUTO_INCREMENT,
    id_ordonnance       INT NOT NULL,
    id_medicament       INT NOT NULL,
    dose_matin          INT NOT NULL DEFAULT 0,
    dose_midi           INT NOT NULL DEFAULT 0,
    dose_soir           INT NOT NULL DEFAULT 0,
    duree_jours         INT NOT NULL,
    CONSTRAINT fk_ordmed_ordonnance FOREIGN KEY (id_ordonnance)
        REFERENCES ordonnance(id) ON DELETE CASCADE,
    CONSTRAINT fk_ordmed_medicament FOREIGN KEY (id_medicament)
        REFERENCES medicament(id),
    CONSTRAINT ck_ordmed_valeurs CHECK (
        dose_matin >= 0 AND dose_midi >= 0 AND dose_soir >= 0
        AND (dose_matin + dose_midi + dose_soir) > 0
        AND duree_jours > 0
    )
);