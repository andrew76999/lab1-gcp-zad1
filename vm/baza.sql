-- Skrypt tworzacy baze, uzytkownika i dane testowe (MariaDB)
-- UWAGA: TWOJE_HASLO to wartosc zastepcza, prawdziwe haslo nie jest w repozytorium.

CREATE DATABASE lab1db CHARACTER SET utf8mb4;
CREATE USER 'lab1user'@'localhost' IDENTIFIED BY 'TWOJE_HASLO';
GRANT SELECT, INSERT ON lab1db.* TO 'lab1user'@'localhost';
FLUSH PRIVILEGES;

USE lab1db;
CREATE TABLE uslugi (
  id INT AUTO_INCREMENT PRIMARY KEY,
  model VARCHAR(20),
  przyklad VARCHAR(100),
  dostawca VARCHAR(50)
);

INSERT INTO uslugi (model, przyklad, dostawca) VALUES
 ('IaaS', 'Compute Engine', 'Google Cloud'),
 ('IaaS', 'EC2', 'AWS'),
 ('PaaS', 'App Engine', 'Google Cloud'),
 ('PaaS', 'Elastic Beanstalk', 'AWS'),
 ('SaaS', 'Google Workspace', 'Google'),
 ('Serverless', 'Cloud Run functions', 'Google Cloud');

SELECT * FROM uslugi;
