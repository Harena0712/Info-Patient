# Sprint Info Patient
## Vue d'ensemble
```
    Omena id unique associer a un QR Code lier a un url avec id comme parametre, va dans un autre url php qui appel une fonction java pour afficher les info
    Information limiter si info via QR code contrairement au plateforme java

    Creation d'une modele qui predis le maladie du paitent via a ces symptomes 

    Monolitique : une seul chose a deployer et tout les fonctionnalite sont dans ce seul fichier(exemple un seul war a deployer), c'est a dire un seul code pour tout (que java ou php, ...)

    Micro service : Separer les fonctionnaliter pour les isoler selon leur module et chois libre pour le language et base de donnee 
```
## Spirnt 1 (Gestion patient)
```
    Creation d'une table pour les patients, juste id et etat civil comme attribue 
    Gestion des patient (un simple crud)
    creation de role pour protection (2 roles) : patient et medecien 
```

## Sprint 2 (Associer un QR code avec un url contenant l'id du patient)
```
    Creation d'une fonction getAll annoter par @JSON Pour retourner du json
    Creation d'un programme main autonome (language php) qui prend tout les patients grace au fonction getAll, utiliser cette fonction par API
    Le programme autonome generer un qrcode (fichier jpeg) pour chaque patient qui en a pas encore, chaque qr code a un url "localhost:77/patient/[id]" a mettre dans un repertoire du CDN 'usr/local/cdn/patient/[id]/qrcode/1-qrcode.jpeg'
    Utilisation d'un CDN (njx d'une apache et utiliser un virtuale host) pour y mettre les images des QR code et les servir

    Ne pas oublier de supprimer le qr code d'un patient quand on supprime un patient
```

## Sprint 2 prime (Traitement de l'url du QR code)
```
    Prendre l'url donner par le QR code et prendre l'id du patient dans l'url pour avoir la fiche du patient via un api endpointe et l'afficher. Utiliser php pour faire cette traitement et l'affichage

    Afficher aussi le QR code du patient dans son fiche
```

## Sprint 3 (Message brocker)
```
    installer RABBIT-MQ
    Producer et consumer 
```

## Sprint 4 (Consultation)
```
    Creer les tables : emplacement (pas besoin d'interface), consultation (id_emplacement, id_docteur, id_patient, date et heure), medicament(id, libelle)
    Dans l'inertface afficher vie QR code, ajoute un bouton pour faire une consultation 
    Genere une ordonnance avec les parametres (temperature, poids, pulsation, tension (les 2 chiffres))
    Il y a aussi une le pogologie [1 - 1 - 1] avec duree du traitement de cette medicament dans l'ordonnance
    Affiche la liste de tout les ordonnance du patient dans sa fiche et dans la fiche du QR code aussi (le plus important)
```