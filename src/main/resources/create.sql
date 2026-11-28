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