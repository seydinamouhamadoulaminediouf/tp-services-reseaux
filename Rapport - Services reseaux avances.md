

Par
## Seydina Mouhamadou Lamine DIOUF et 
## Yero SO



# TP 1 : Mise en place du protocole SSH

## 1. Installation de SSH


<img src="images/Screenshot 2026-11-18 214637.png" alt="Screenshot 2026-11-18 214637.png">


<img src="images/Screenshot 2026-11-18 213659.png" alt="Screenshot 2026-11-18 213659.png">


<img src="images/Screenshot 2026-11-18 214331.png" alt="Screenshot 2026-11-18 214331.png">

Vérifier que le port 22 est ouvert

<img src="images/Pasted image 20261118220336.png" alt="Pasted image 20261118220336.png">


## 2. Connexion SSH depuis le client

<img src="images/Pasted image 20261118220942.png" alt="Pasted image 20261118220942.png|624">


<img src="images/Pasted image 20261118221341.png" alt="Pasted image 20261118221341.png">

## 3. Configuration des clés SSH
	
	3.1 Générer une paire de clés SSH sur la machine serveur :

<img src="images/Pasted image 20261118221921.png" alt="Pasted image 20261118221921.png">

	3.1 Vérifier la présence du fichier

<img src="images/Pasted image 20261118222441.png" alt="Pasted image 20261118222441.png">

	3.3 Voir son contenu

<img src="images/Screenshot 2026-11-18 222430.png" alt="Screenshot 2026-11-18 222430.png">

	3.4 Copier la clé publique du serveur sur le client

Le client étant ma machine Windows ne disposant pas de serveur SSH, la copie de la clé publique du serveur vers le client a été réalisée depuis le client plutôt que depuis le serveur ; le résultat est identique : la clé publique du serveur est présente sur le client.

<img src="images/Pasted image 20261118224608.png" alt="Pasted image 20261118224608.png">

	3.5 verification de la presence du fichier sur le client

<img src="images/Pasted image 20261118225537.png" alt="Pasted image 20261118225537.png">

	3.6 verification de la connectivite sans mot de passe

L’authentification par clé se fait sur la machine qui reçoit la connexion : pour que le client Windows se connecte sans mot de passe au serveur, sa clé publique doit être enregistrée dans le fichier `authorized_keys` du serveur.

<img src="images/Pasted image 20261118230917.png" alt="Pasted image 20261118230917.png">


## 4. Tunnel ssh en ligne de commande


<img src="images/Pasted image 20261119001308.png" alt="Pasted image 20261119001308.png">



<img src="images/Pasted image 20261119001224.png" alt="Pasted image 20261119001224.png">




<img src="images/Screenshot 2026-11-18 232454.png" alt="Screenshot 2026-11-18 232454.png">



<img src="images/Screenshot 2026-11-18 233338.png" alt="Screenshot 2026-11-18 233338.png">


Sur la base de donnee

<img src="images/Pasted image 20261119011653.png" alt="Pasted image 20261119011653.png">


---

# TP 2 : Configuration et Utilisation de Remote Desktop Protocol (RDP)

## Partie 1 : Activer le Bureau à Distance sur le Serveur Windows

1. Vérification de la Version de Windows :

<img src="images/Pasted image 20261122155717.png" alt="Pasted image 20261122155717.png">

2. Activer le Bureau à Distance :

<img src="images/Pasted image 20261122155851.png" alt="Pasted image 20261122155851.png">

3. Configurer l'Accès des Utilisateurs : 

<img src="images/Pasted image 20261122163231.png" alt="Pasted image 20261122163231.png">

3. Vérifier les Paramètres du Pare-feu : 

<img src="images/Pasted image 20261122161859.png" alt="Pasted image 20261122161859.png">

<img src="images/Pasted image 20261122162413.png" alt="Pasted image 20261122162413.png">


## Partie 3 : Connexion au Serveur RDP depuis un Client Linux 

1. Installer un Client RDP (Remmina ou FreeRDP) :

<img src="images/Pasted image 20261122172037.png" alt="Pasted image 20261122172037.png">

2. Lancer Remmina et Configurer la Connexion :

<img src="images/Screenshot 2026-11-22 173514.png" alt="Screenshot 2026-11-22 173514.png">

3. Tester la Connexion :

<img src="images/Screenshot 2026-11-22 175657.png" alt="Screenshot 2026-11-22 175657.png">

4. Partie 4 : Activation du service RDP sous virtualbox pour accès à une machine

<img src="images/Screenshot 2026-11-22 192450.png" alt="Screenshot 2026-11-22 192450.png">


depuis la machine windows

<img src="images/Screenshot 2026-11-22 192432.png" alt="Screenshot 2026-11-22 192432.png">



<img src="images/Screenshot 2026-11-22 193417.png" alt="Screenshot 2026-11-22 193417.png">

<img src="images/Screenshot 2026-11-22 193417.png" alt="Screenshot 2026-11-22 193417.png">


---

# TP 3 : Configuration et Utilisation de VNC et NoVNC
## Partie 1 : Installation et Configuration du Serveur VNC

1. Mise à jour de la machine :

![](images/vnc_p1_1.png)

2. Installation du Serveur VNC :

![](images/vnc_p1_2.png)

3. Configuration de l'Environnement de Bureau :

![](images/vnc_p1_3.png)

4. Initialisation du Serveur VNC

![](images/vnc_p1_4.png)

5. Arrêter le Serveur pour Configuration Avancée :

![](images/vnc_p1_5.png)

6. Personnaliser le Fichier de Configuration :

![](images/vnc_p1_6.png)

Assurez-vous que le script est exécutable :

![](images/vnc_p2_1.png)

![](images/vnc_p2_2.png)

## Partie 2 : Connexion depuis une Machine Cliente

1. Installation du Client VNC sur la Machine Cliente

Le client est sur MacOs est celui-ci a déjà un VNC intégré or celui a déjà un client VNC (Virtual Network Computing) intégré, l'app Partage d'écran.

2. Connexion au Serveur VNC :

![](images/vnc_p2_3.png)

-localhost no : le serveur écoute sur toutes les interfaces réseau de la VM, pas seulement en local. Pourquoi le faire ? Car A cause du « localhost = yes » dans les fichiers de configuration VNC.

![](images/vnc_p2_4.png)

ouvrir l'app associée (Partage d'écran)

![](images/vnc_p2_5.png)

![](images/vnc_p2_6.png)

Entrez le mot de passe défini lors de la configuration initiale du serveur VNC.

3. Test de la Connexion :

![](images/vnc_p3_1.png)

On voit clairement l'environnement de bureau du serveur apparaître sur notre écran.

## Partie 3 : Sécurisation de la Connexion VNC avec un Tunnel SSH

1. Configuration du Tunnel SSH

![](images/vnc_p3_2.png)

Cette commande crée un tunnel sécurisé entre le port 5901 du client et le serveur, en chiffrant le trafic VNC.

2. **Connexion au Serveur VNC via le Tunnel :**

Se connectez-vous à localhost:5901 au lieu de l'adresse IP du serveur.

![](images/vnc_p4_1.png)

![](images/vnc_p4_2.png)

3. **Vérification du Chiffrement :**

Le client VNC va envoyer le trafic à travers le tunnel SSH, le rendant plus sécurisé.

![](images/vnc_p4_3.png)


---

# TP 4 : Mise en Place d'un Accès noVNC pour le Contrôle à Distance via un Navigateur Web

## Étape 1 : installation du Serveur VNC et de noVNC

**1. Mise à jour du système**

Mettre à jour la liste des paquets, puis installer les mises à jour

![](images/novnc_p1_1.png)

**2. Installation du Serveur VNC**

![](images/novnc_p1_2.png)

TigerVNC déjà installé au niveau du TP précèdent.

**3. Installation de noVNC**

Installer git

![](images/novnc_p1_3.png)

Cloner le dépôt noVNC depuis GitHub dans le répertoire /opt/ (dossier des logiciels ajoutés à la main)

![](images/novnc_p2_1.png)

Entrer dans le dossier noVNC et liste son contenu :

![](images/novnc_p2_2.png)

**4. Installation de Websockify**

Installer pip (gestionnaire de paquets Python)

![](images/novnc_p2_3.png)

Problème rencontré :

![](images/novnc_p2_4.png)

Ce problème apparait car Ubuntu récent protège les paquets Python du système (erreur externally-managed-environment) et refuse le « pip3 install global ».

Résolution du problème :

A la place, on peut utiliser « apt install websockify ». Après avoir désinstaller pip3 et supprimer les dépendances devenues inutiles.

![](images/novnc_p3_1.png)

![](images/novnc_p3_2.png)

Alternative qui marche sur Ubuntu récent :

![](images/novnc_p3_3.png)

![](images/novnc_p3_4.png)

## Étape 2 : Configuration du Serveur VNC

1. Lancer une session VNC

![](images/novnc_p3_5.png)

2. Configurer le fichier xstartup

![](images/novnc_p3_6.png)

« unset SESSION_MANAGER » et « unset DBUS_SESSION_BUS_ADDRESS » pour la suppression des variables de la session SSH qui font planter XFCE.

Rendre le fichier exécutable :

![](images/novnc_p4_1.png)

3. Redémarrer la session VNC

![](images/novnc_p4_2.png)

-localhost yes : écoute seulement dans la VM

-geometry 1280x720 : taille de l'écran en pixels.

## Étape 3 : Lancer noVNC et Configurer le Service Web

1. Lancer Websockify pour le Tunneling

Depuis le dossier de noVNC :

![](images/novnc_p4_3.png)

./utils/novnc_proxy : script qui lance websockify et sert la page web noVNC.

--vnc localhost:5901 : adresse du serveur VNC à joindre, dans la VM sur le port 5901.

2. Accéder à noVNC via le Navigateur

Problème rencontré :

![](images/novnc_p5_1.png)

Cause :

Depuis macOS Sequoia, chaque application a besoin d'une autorisation pour parler aux machines du réseau local. Sans elle, le navigateur reçoit exactement cette erreur alors que le Terminal marche.

Résolution du problème :

Réglages Système, puis Confidentialité et sécurité, puis Réseau local, et active Google Chrome (ou Safari). Redémarre le navigateur.

![](images/novnc_p5_2.png)

![](images/novnc_p5_3.png)

Et finalement on obtient le résultat voulu :

![](images/novnc_p6_1.png)

## Étape 5 : Sécuriser la Connexion avec un Tunnel SSH (Optionnel)

1. **Sur la machine cliente (macOS), Créer le tunnel vers le port 6080 de la VM**

![](images/novnc_p6_2.png)

2. **Accédez à noVNC via un navigateur en utilisant l'adresse suivante :** http://localhost:6080/vnc.html

![](images/novnc_p7_1.png)

## Étape 6 : Tests et Vérification

1. **Connexion**

   Se connecter au serveur noVNC à partir d'un navigateur et testez les fonctionnalités.

![](images/novnc_p7_2.png)

2. **Stabilité du Service**

   Après sudo reboot (redemarrage), vncserver -list est vide et le port 6080 n'écoute plus, les deux services doivent être relancés à la main.

   Donc les services VNC et noVNC ne démarrent pas automatiquement.

3. **Questions de Réflexion**

1. Utilité de websockify

Navigateur ne parle pas TCP (Transmission Control Protocol) brut. Il parle HTTP (HyperText Transfer Protocol) et WebSocket (canal bidirectionnel toujours ouvert).

Serveur VNC (Virtual Network Computing) parle RFB (Remote Framebuffer) sur TCP.

Websockify = traducteur WebSocket vers TCP, et inversement. Il sert aussi la page noVNC.

2. noVNC contre clients VNC standards

noVNC : dans le navigateur (JavaScript, HTML5), rien à installer, passe par websockify.

Client standard (RealVNC, TigerVNC Viewer) : logiciel à installer, RFB direct sur TCP, pas de websockify.

3. noVNC contre application native

Avantages : zéro installation, marche sur tout appareil avec navigateur, un seul port (6080).

Inconvénients : websockify en plus à maintenir, moins fluide, pas chiffré par défaut (HTTP sans certificat, d'où le tunnel SSH), copier-coller et touches spéciales limités, port 6080 exposé sur le réseau.
