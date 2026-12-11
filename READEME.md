# Info-Patient : commandes utiles

Application Java (WAR sur Tomcat) avec génération de QR codes patient.
Chaque patient a un QR code qui ouvre sa fiche (et ses ordonnances) sur un téléphone.

## Architecture

| Élément | Rôle | Port |
|---|---|---|
| Tomcat (`InfoPatien.war`) | Application Java, API JSON, redirection du QR | 8080 |
| Apache (CDN) | Sert les images des QR codes | 8082 |
| Serveur PHP (`fichePatient/`) | Fiche affichée après le scan | 8090 |
| RabbitMQ | File de messages `qrcode.generer` | 5672 (appli), 15672 (interface web) |

Chemin des images : `/usr/local/cdn/patient/[id]/qrcode/[id]-qrcode.jpeg`
URL des images : `http://<IP_du_PC>:8082/patient/[id]/qrcode/[id]-qrcode.jpeg`

Déroulement d'un scan :

```
QR  →  http://<IP>:8080/InfoPatien/patient/[id]   (Tomcat)
    →  redirection vers http://<IP>:8090/fiche.php?id=[id]   (PHP)
```

Remarques :
- Le port 77 est bloqué par les navigateurs (`ERR_UNSAFE_PORT`), ne pas l'utiliser.
- Dans tous les chemins, les dossiers contenant des espaces (`Framework Mr Naina`) doivent être entre guillemets.
- L'IP du PC change selon le réseau : la vérifier avec `hostname -I`. Si elle change, mettre à jour `APP_URL` dans `qr_functions.php` puis régénérer les QR (voir plus bas).

---

## 1. Compiler et déployer l'application Java

### Avec Maven (méthode actuelle)

```bash
mvn clean package
cp target/InfoPatien.war ~/Documents/ITU/S5/tomcat10/webapps/
```

### Redéploiement propre (si le WAR ne se met pas à jour)

```bash
mvn clean package

rm -rf ~/Documents/ITU/S5/tomcat10/webapps/InfoPatien
rm -rf ~/Documents/ITU/S5/tomcat10/work/Catalina/localhost/InfoPatien
cp target/InfoPatien.war ~/Documents/ITU/S5/tomcat10/webapps/
```

### Sans Maven (ancienne méthode, avec le jar du framework)

```bash
javac -cp "WEB-INF/lib/FrontServletController.jar:WEB-INF/lib/servlet-api.jar" -d WEB-INF/classes $(find src -name "*.java")
jar -cvf InfoPatien.war WEB-INF/
cp InfoPatien.war ~/Documents/ITU/S5/tomcat10/webapps/
```

### Vérifier le contenu du framework

```bash
jar -tf FrontServletController.jar
```

> Si le framework (HFramework) est modifié, faire `mvn install` dans son projet **avant** de recompiler l'application, sinon l'ancienne version du jar (dans `~/.m2`) est utilisée.

---

## 2. Tomcat : démarrer, arrêter, lire les logs

```bash
cd ~/Documents/ITU/S5/tomcat10/bin
./startup.sh
./shutdown.sh
```

Si Tomcat ne s'arrête pas (erreur « Connexion refusée » sur le port 8005) :

```bash
ps aux | grep "[b]ootstrap.jar" | cut -c1-80    # trouver le PID
kill <pid>
sleep 5
kill -9 <pid>                                    # seulement si kill simple échoue
sudo ss -tlnp | grep -E ':8080|:8005'            # aucun résultat attendu
```

> Ne jamais avoir deux Tomcat en même temps (par exemple un lancé depuis l'IDE et un avec `startup.sh`).
> Après une mise à jour de Java par `apt`, **redémarrer Tomcat**, sinon le lancement de programmes externes échoue (`Failed to exec spawn helper`).

### Logs en temps réel

```bash
cd ~/Documents/ITU/S5/tomcat10/logs
tail -f catalina.out
tail -f catalina.out | grep "\[QR\]"             # seulement les messages QR
```

### Comprendre une erreur

```bash
grep -B 30 "CoyoteAdapter.service" catalina.out | tail -50
grep -n "Caused by" catalina.out | tail -5       # cause réelle d'une exception
```

Erreur au démarrage de l'application :

```bash
cat localhost.2026-10-15.log                     # adapter la date du jour
```

### Tester l'application

```bash
curl -i "http://localhost:8080/InfoPatien/api/fiche-patient?id=16"
curl -s "http://localhost:8080/InfoPatien/api/patient-ids"
curl -i "http://localhost:8080/InfoPatien/patient/16"      # doit répondre 302 vers :8090/fiche.php?id=16
```

---

## 3. Base de données (MySQL, base `info_patient`)

Réinitialiser les tables (l'ordre est important : les tables qui référencent passent avant celles qui sont référencées) :

```sql
DROP TABLE IF EXISTS ordonnance_medicament;
DROP TABLE IF EXISTS ordonnance;
DROP TABLE IF EXISTS consultation;
DROP TABLE IF EXISTS medicament;
DROP TABLE IF EXISTS emplacement;
DROP TABLE IF EXISTS utilisateur;
DROP TABLE IF EXISTS patient;
DROP TABLE IF EXISTS role;
```

> Après un reset, les ids repartent de 1 : vider aussi les anciens QR (voir section 8) avant de les régénérer.

---

## 4. CDN (Apache)

### Installation

```bash
sudo apt update
sudo apt install apache2

sudo mkdir -p /usr/local/cdn/patient
sudo chown -R $USER:www-data /usr/local/cdn
sudo chmod -R 755 /usr/local/cdn
```

### Port d'écoute

Dans `/etc/apache2/ports.conf`, ajouter :

```apache
Listen 8082
```

### Virtual host

Créer `/etc/apache2/sites-available/cdn.conf` :

```apache
<VirtualHost *:8082>
    ServerName cdn.localhost
    DocumentRoot /usr/local/cdn

    <Directory /usr/local/cdn>
        Options -Indexes
        AllowOverride None
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/cdn_error.log
    CustomLog ${APACHE_LOG_DIR}/cdn_access.log combined
</VirtualHost>
```

### Activer et tester

```bash
sudo a2ensite cdn.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
sudo ss -tlnp | grep 8082

curl -I http://localhost:8082/patient/16/qrcode/16-qrcode.jpeg    # 200 OK attendu
sudo tail -f /var/log/apache2/cdn_error.log
```

En cas d'erreur 403 : `namei -l /usr/local/cdn/patient/16/qrcode/16-qrcode.jpeg`

---

## 5. RabbitMQ

### Installation

```bash
sudo apt install rabbitmq-server
sudo systemctl enable --now rabbitmq-server
sudo rabbitmq-plugins enable rabbitmq_management

systemctl status rabbitmq-server
sudo ss -tlnp | grep -E ':5672|:15672'
```

Interface web : <http://localhost:15672> (identifiants `guest` / `guest`, valables seulement depuis le PC).
La file `qrcode.generer` apparaît dans l'onglet **Queues and Streams** après le premier lancement du consumer ou du producer.

### Surveiller les files

```bash
sudo rabbitmqctl list_queues name messages consumers
sudo rabbitmqctl list_connections
watch -n 1 "sudo rabbitmqctl list_queues name messages consumers"
```

- `messages` qui monte : le consumer n'est pas lancé.
- `consumers` doit valoir 1 quand `php consumer.php` tourne.

---

## 6. Programmes PHP de génération des QR codes

Dossier : `~/Documents/ITU/S5/Framework Mr Naina/Info-Patient/autonome`

| Fichier | Rôle |
|---|---|
| `qr_functions.php` | Configuration (`APP_URL`, `CDN_DIR`) et fonctions `cheminQr()` / `genererQr()` |
| `consumer.php` | Écoute RabbitMQ et crée le QR de chaque patient annoncé |
| `regenerer.php` | Régénère les QR des ids donnés en argument |
| `generer_manquants.php` | Demande les ids à l'API Java et crée les QR manquants |

### Installation

```bash
cd "/home/harena/Documents/ITU/S5/Framework Mr Naina/Info-Patient/autonome"

sudo apt install php-gd php-curl
composer require endroid/qr-code
composer require php-amqplib/php-amqplib

ls vendor | grep -E "endroid|php-amqplib"        # vérifier l'installation
```

Les messages `PHP Warning ... pdo_pgsql` et les `Deprecation Notice` sont sans conséquence.

### Configuration de `qr_functions.php`

```php
const APP_URL = 'http://192.168.1.185:8080/InfoPatien';   // IP du PC : hostname -I
const CDN_DIR = '/usr/local/cdn/patient';
```

Le QR encode `APP_URL . "/patient/$id"`.

### Lancer le consumer (écoute RabbitMQ)

```bash
php consumer.php                                          # reste actif : "En attente de messages..."

nohup php consumer.php >> consumer.log 2>&1 &             # en arrière-plan
pkill -f consumer.php                                     # l'arrêter
```

> Le consumer charge `qr_functions.php` au démarrage : après toute modification, le **redémarrer**.

### Régénérer des QR codes

```bash
php regenerer.php 16                                      # un patient
php regenerer.php 11 12 13                                # plusieurs patients
php regenerer.php $(ls /usr/local/cdn/patient)            # tous ceux qui ont déjà un dossier
```

### Générer les QR manquants (via l'API Java)

Nécessite que Tomcat tourne (route `api/patient-ids`).

```bash
php generer_manquants.php                                 # seulement les QR absents
php generer_manquants.php --force                         # tous, même existants
```

Automatisation (toutes les minutes) :

```bash
crontab -e
```
```
* * * * * php "/home/harena/Documents/ITU/S5/Framework Mr Naina/Info-Patient/autonome/generer_manquants.php" >> /tmp/qr-manquants.log 2>&1
```

### Vérifier

```bash
ls /usr/local/cdn/patient/*/qrcode/
ls -lt /usr/local/cdn/patient/*/qrcode/ | head
```

---

## 7. Fiche patient PHP (page ouverte après le scan)

```bash
cd "/home/harena/Documents/ITU/S5/Framework Mr Naina/Info-Patient/fichePatient"
php -S 0.0.0.0:8090
```

`0.0.0.0` est nécessaire pour que le téléphone puisse accéder à la page. Le serveur doit rester lancé.

Tests :

```bash
curl -i "http://localhost:8090/fiche.php?id=16"           # depuis le PC : 200 OK
```

Depuis le téléphone (même Wi-Fi) : `http://<IP_du_PC>:8090/fiche.php?id=16`

---

## 8. Après un changement d'adresse IP ou de reset de la base

```bash
hostname -I                                               # nouvelle IP
# 1. modifier APP_URL dans qr_functions.php
# 2. redémarrer le consumer (Ctrl + C puis php consumer.php)
# 3. régénérer les QR :
php regenerer.php $(ls /usr/local/cdn/patient)
```

Après un reset complet de la base (les ids repartent de 1), supprimer d'abord les anciens QR :

```bash
rm -r /usr/local/cdn/patient/*
php generer_manquants.php
```

---

## 9. Pare-feu et réseau

```bash
hostname -I                                               # IP du PC
sudo ufw status
sudo ufw allow 8080/tcp
sudo ufw allow 8082/tcp
sudo ufw allow 8090/tcp
sudo ss -tlnp | grep -E ':8080|:8082|:8090'               # doit afficher * ou 0.0.0.0, pas 127.0.0.1
```

Le téléphone doit être sur le **même Wi-Fi** que le PC.

---

## 10. Dépannage rapide

| Symptôme | Cause probable | Solution |
|---|---|---|
| `ERR_UNSAFE_PORT` | Port bloqué par le navigateur (77) | Utiliser 8080 / 8090 |
| « `patient/16` non trouvée » | Anciens QR ou servlet de redirection absente | Vérifier `curl -i .../InfoPatien/patient/16`, régénérer les QR |
| `Not Found` sur `fiche.php` | `php -S` lancé hors du dossier `fichePatient` | Relancer depuis ce dossier |
| Image du QR cassée sur le téléphone | URL en `localhost` | Utiliser l'IP du PC (`fiche.php` reprend l'hôte de la page) |
| `Failed to exec spawn helper` | Java mis à jour pendant que Tomcat tournait | Redémarrer Tomcat |
| `Appel API impossible` | Tomcat arrêté ou mauvaise route | Vérifier Tomcat et l'URL dans le script |
| Consumers = 0 dans RabbitMQ | `consumer.php` non lancé | `php consumer.php` |
| `curl error 28` (Composer) | Pas de connexion ou DNS | Vérifier `ping repo.packagist.org` |
| Ancienne image après régénération | Cache du navigateur | `Ctrl + F5` |