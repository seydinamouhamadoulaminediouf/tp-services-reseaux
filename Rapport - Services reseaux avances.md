

Par
## Seydina Mouhamadou Lamine DIOUF et 
## Yero SO


# TP 1 : Mise en place du protocole SSH

## Introduction

SSH (Secure Shell) permet d'administrer une machine à distance à travers un canal chiffré. Ce TP met en place un serveur OpenSSH sur une machine virtuelle Ubuntu, s'y connecte depuis un client Windows, remplace le mot de passe par une authentification par clés, puis utilise des tunnels SSH pour atteindre des services (Apache, MariaDB) qui ne sont pas exposés directement.

## 1. Installation de SSH


<img src="images/Screenshot 2026-11-18 214637.png" alt="Screenshot 2026-11-18 214637.png">

*Le paquet openssh-server est installé (version 1:10.2p1-2ubuntu3.8).*


<img src="images/Screenshot 2026-11-18 213659.png" alt="Screenshot 2026-11-18 213659.png">

*Activation du service au démarrage avec « systemctl enable ssh ».*


<img src="images/Screenshot 2026-11-18 214331.png" alt="Screenshot 2026-11-18 214331.png">

*Démarrage du service : le statut est « active (running) ».*

Vérifier que le port 22 est ouvert

<img src="images/Pasted image 20261118220336.png" alt="Pasted image 20261118220336.png">

*Le serveur écoute bien sur le port 22, en IPv4 et en IPv6 (LISTEN).*


## 2. Connexion SSH depuis le client

<img src="images/Pasted image 20261118220942.png" alt="Pasted image 20261118220942.png|624">

*Adresse du serveur : 192.168.1.10 sur l'interface enp0s3, utilisée par le client pour se connecter.*


<img src="images/Pasted image 20261118221341.png" alt="Pasted image 20261118221341.png">

*Connexion depuis PowerShell : l'empreinte de l'hôte est acceptée à la première connexion, puis le mot de passe donne accès au serveur.*

## 3. Configuration des clés SSH
	
	3.1 Générer une paire de clés SSH sur la machine serveur :

<img src="images/Pasted image 20261118221921.png" alt="Pasted image 20261118221921.png">

*Génération de la paire de clés ed25519 : une clé privée (id_ed25519) et une clé publique (id_ed25519.pub).*

	3.1 Vérifier la présence du fichier

<img src="images/Pasted image 20261118222441.png" alt="Pasted image 20261118222441.png">

*Le dossier ~/.ssh contient les deux clés et le fichier authorized_keys.*

	3.3 Voir son contenu

<img src="images/Screenshot 2026-11-18 222430.png" alt="Screenshot 2026-11-18 222430.png">

	3.4 Copier la clé publique du serveur sur le client

Le client étant ma machine Windows ne disposant pas de serveur SSH, la copie de la clé publique du serveur vers le client a été réalisée depuis le client plutôt que depuis le serveur ; le résultat est identique : la clé publique du serveur est présente sur le client.

<img src="images/Pasted image 20261118224608.png" alt="Pasted image 20261118224608.png">

*Copie de la clé publique du serveur vers le client avec scp (108 octets transférés).*

	3.5 verification de la presence du fichier sur le client

<img src="images/Pasted image 20261118225537.png" alt="Pasted image 20261118225537.png">

*La clé publique est bien présente sur le client Windows.*

	3.6 verification de la connectivite sans mot de passe

L’authentification par clé se fait sur la machine qui reçoit la connexion : pour que le client Windows se connecte sans mot de passe au serveur, sa clé publique doit être enregistrée dans le fichier `authorized_keys` du serveur.

<img src="images/Pasted image 20261118230917.png" alt="Pasted image 20261118230917.png">

*La clé publique du client est ajoutée à authorized_keys du serveur. La connexion suivante se fait sans demande de mot de passe.*


## 4. Tunnel ssh en ligne de commande


<img src="images/Pasted image 20261119001308.png" alt="Pasted image 20261119001308.png">

*Apache2 est activé et démarré (version 2.4.66, statut « active (running) »).*



<img src="images/Pasted image 20261119001224.png" alt="Pasted image 20261119001224.png">

*MariaDB 11.8.6 est activé et démarré.*




<img src="images/Screenshot 2026-11-18 232454.png" alt="Screenshot 2026-11-18 232454.png">

*Tunnel SSH : le port local 1024 du client est relié au port 80 du serveur (« ssh -L 1024:127.0.0.1:80 »).*



<img src="images/Screenshot 2026-11-18 233338.png" alt="Screenshot 2026-11-18 233338.png">

*La page par défaut d'Apache s'affiche sur localhost:1024 : elle arrive bien par le tunnel.*


Sur la base de donnee

<img src="images/Pasted image 20261119011653.png" alt="Pasted image 20261119011653.png">

*Connexion à MariaDB depuis le client Windows par le port local 3307 : le nom d'hôte renvoyé est celui du serveur et la base db_ssh_tp est visible.*


## Conclusion

Ce TP a permis d'installer et de vérifier un serveur SSH, de s'y connecter depuis un autre poste, de se passer du mot de passe grâce aux clés publique/privée, et d'accéder à un site web et à une base de données par des tunnels SSH. Le tunnel chiffre tout le trafic et évite d'exposer directement Apache ou MariaDB sur le réseau.

---

# TP 2 : Configuration et Utilisation de Remote Desktop Protocol (RDP)

## Introduction

RDP (Remote Desktop Protocol) est le protocole de Microsoft pour prendre le contrôle du bureau d'une machine à distance. Ce TP active le Bureau à distance sur un serveur Windows, s'y connecte depuis un client Linux avec Remmina, puis active le serveur RDP intégré à VirtualBox pour accéder à une machine virtuelle depuis Windows.

## Partie 1 : Activer le Bureau à Distance sur le Serveur Windows

1. Vérification de la Version de Windows :

<img src="images/Pasted image 20261122155717.png" alt="Pasted image 20261122155717.png">

*Windows 11 Professionnel : cette édition permet d'activer le serveur Bureau à distance.*

2. Activer le Bureau à Distance :

<img src="images/Pasted image 20261122155851.png" alt="Pasted image 20261122155851.png">

*Le Bureau à distance est activé dans Système, avec le nom du PC à utiliser pour s'y connecter.*

3. Configurer l'Accès des Utilisateurs : 

<img src="images/Pasted image 20261122163231.png" alt="Pasted image 20261122163231.png">

*Le compte autorisé à se connecter à distance figure dans la liste des utilisateurs du Bureau à distance.*

3. Vérifier les Paramètres du Pare-feu : 

<img src="images/Pasted image 20261122161859.png" alt="Pasted image 20261122161859.png">

*Remote Desktop est autorisé à traverser le pare-feu Windows (profils privé et public).*

<img src="images/Pasted image 20261122162413.png" alt="Pasted image 20261122162413.png">

*Les règles entrantes Remote Desktop (TCP et UDP) sont activées.*


## Partie 3 : Connexion au Serveur RDP depuis un Client Linux 

1. Installer un Client RDP (Remmina ou FreeRDP) :

<img src="images/Pasted image 20261122172037.png" alt="Pasted image 20261122172037.png">

*Installation du plugin RDP de Remmina (remmina-plugin-rdp) sur Ubuntu.*

2. Lancer Remmina et Configurer la Connexion :

<img src="images/Screenshot 2026-11-22 173514.png" alt="Screenshot 2026-11-22 173514.png">

*Profil de connexion Remmina : protocole RDP, adresse du serveur 192.168.1.5 et identifiants.*

3. Tester la Connexion :

<img src="images/Screenshot 2026-11-22 175657.png" alt="Screenshot 2026-11-22 175657.png">

*Remmina demande une confirmation : une session est déjà ouverte sur le serveur et sera déconnectée si on continue.*

4. Partie 4 : Activation du service RDP sous virtualbox pour accès à une machine

<img src="images/Screenshot 2026-11-22 192450.png" alt="Screenshot 2026-11-22 192450.png">

*Réglages VirtualBox, onglet Affichage puis Bureau à distance : serveur activé sur le port 3390.*


depuis la machine windows

<img src="images/Screenshot 2026-11-22 192432.png" alt="Screenshot 2026-11-22 192432.png">

*Depuis Windows, le client Bureau à distance vise 127.0.0.1:3390.*



<img src="images/Screenshot 2026-11-22 193417.png" alt="Screenshot 2026-11-22 193417.png">

*Le bureau Ubuntu de la machine virtuelle s'affiche dans la fenêtre de connexion : l'accès RDP fonctionne.*

<img src="images/Screenshot 2026-11-22 193417.png" alt="Screenshot 2026-11-22 193417.png">


## Conclusion

Le Bureau à distance a été activé sur Windows (avec les droits utilisateur et le pare-feu), puis utilisé depuis un client Linux. Le serveur RDP de VirtualBox a ensuite permis d'accéder au bureau d'une machine virtuelle Ubuntu depuis Windows. Dans les deux cas, la connexion repose sur le port RDP (3389 par défaut, 3390 ici pour VirtualBox).

---

# TP 3 : Configuration et Utilisation de VNC et NoVNC

## Introduction

VNC (Virtual Network Computing) affiche et contrôle à distance le bureau graphique d'une machine, via le protocole RFB. Ce TP installe le serveur TigerVNC avec le bureau XFCE sur Ubuntu, s'y connecte depuis un client macOS, puis protège la connexion avec un tunnel SSH, car VNC n'est pas chiffré par défaut.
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


## Conclusion

Le serveur VNC fonctionne et le bureau XFCE de la machine s'affiche sur le client. En passant par le tunnel SSH (localhost:5901), le trafic VNC est chiffré et le port VNC n'a plus besoin d'être ouvert sur le réseau.

---

# TP 4 : Mise en Place d'un Accès noVNC pour le Contrôle à Distance via un Navigateur Web

## Introduction

noVNC est un client VNC écrit en JavaScript : il permet d'accéder au bureau d'une machine depuis un simple navigateur, sans rien installer côté client. Il s'appuie sur websockify, qui traduit les WebSockets du navigateur en TCP pour le serveur VNC. Ce TP installe noVNC et websockify, configure la session VNC, puis sécurise l'accès avec un tunnel SSH.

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


## Conclusion

L'accès au bureau distant par navigateur fonctionne, avec noVNC sur le port 6080 et websockify comme passerelle vers le port VNC 5901. Deux limites apparaissent : le trafic n'est pas chiffré par défaut (d'où le tunnel SSH) et les services ne redémarrent pas seuls après un reboot. Les problèmes rencontrés (pip bloqué par Ubuntu, autorisation réseau local sous macOS) ont été résolus et documentés.

---

# TP 5 : Mise en place d'un serveur DHCP avec Kea et MariaDB

## Introduction

Le protocole DHCP attribue automatiquement une configuration IP (adresse, passerelle, durée du bail) aux machines d'un réseau, par l'échange DORA (Discover, Offer, Request, Acknowledge). Ce TP installe le serveur DHCP Kea sur une machine Linux avec une IP fixe (192.168.10.1/24) et deux clients. Les baux sont d'abord stockés dans un fichier (memfile), puis dans une base MariaDB.

1- Creer 3 machines

![](images/dhcp_p1_1.png)

Serveur (Linux) :

Carte 1: *Network Mode* = **Shared Network**. C'est l'équivalent du NAT (Network Address Translation, traduction d'adresses réseau), donc Internet.

Carte2 : *Network Mode* = **Host Only**

CLIENT1 (Linux 2) et CLIENT2 (Linux 3) :

Une seule carte : Network Mode = Host Only.

2- Identifier les interfaces, fixer l'IP du serveur

MACHINE 1 : SERVEUR

Étape 1 : Vérifier les noms des cartes

![](images/dhcp_p1_2.png)

Étape 2 : Donner l'IP fixe à enp0s2

Lister les fichiers netplan existants pour connaître le nom exact

![](images/dhcp_p1_3.png)

Ouvrir le fichier de configuration réseau

![](images/dhcp_p1_4.png)

![](images/dhcp_p2_1.png)

enp0s1 : Carte NAT : reçoit son IP automatiquement, sert à accéder à Internet

enp0s2 : Carte du réseau interne : IP fixe, pas de demande DHCP

Rendre le fichier lisible uniquement par root (netplan l'exige)

![](images/dhcp_p2_2.png)

Appliquer la configuration

![](images/dhcp_p2_3.png)

Vérifier que enp0s2 doit avoir 192.168.10.1/24

![](images/dhcp_p2_4.png)

Étape 3 : Installer et vérifier

Rafraîchir la liste des paquets

![](images/dhcp_p2_5.png)

![](images/dhcp_p2_6.png)

Installer les trois paquets

![](images/dhcp_p2_7.png)

On peut voir que les 3 paquets sont déjà présentes. Sinon il fallait faire la commande « sudo apt install -y kea-dhcp4-server mariadb-server kea-admin ».

Étape 4 : Sauvegarder puis configurer Kea

Sauvegarder du fichier d'origine

![](images/dhcp_p3_1.png)

![](images/dhcp_p3_2.png)

Étape 5 : Tester, démarrer, journaliser

![](images/dhcp_p3_3.png)

![](images/dhcp_p3_4.png)

Suit les logs en direct :

![](images/dhcp_p4_1.png)

**Étape 6 : configurer les 2 clients et vérifier**

Sur CLIENT1 puis CLIENT2 :

![](images/dhcp_p4_2.png)

Couper puis rallumer la carte : elle refait un cycle DORA

![](images/dhcp_p4_3.png)

Après : doit afficher une IP entre 192.168.10.100 et 192.168.10.200

![](images/dhcp_p4_4.png)

On a bien 192.168.10.101

Tester la liaison avec le serveur

![](images/dhcp_p4_5.png)

Afficher la passerelle reçue

![](images/dhcp_p5_1.png)

Sur le SERVEUR, les baux stockés dans le fichier memfile :

![](images/dhcp_p5_2.png)

**Étape 7 : préparer la base de données**

Ouvrir la console MariaDB en root

![](images/dhcp_p5_3.png)

Créer la base et l'utilisateur MariaDB et son utilisateur, puis importer le schéma des tables.

![](images/dhcp_p5_4.png)

Créer toutes les tables de Kea dans la base kea

![](images/dhcp_p5_5.png)

Lister les tables créées

![](images/dhcp_p6_1.png)

![](images/dhcp_p6_2.png)

**Étape 8 : basculer Kea sur la base de données**

Objectif : remplacer le stockage memfile par MariaDB.

Sauvegarder la configuration memfile :

![](images/dhcp_p6_3.png)

![](images/dhcp_p7_1.png)

Tester la syntaxe

![](images/dhcp_p7_2.png)

Redémarrer pour appliquer

![](images/dhcp_p7_3.png)

Étape 9 : refaire un échange DHCP et prouver le stockage

Sur CLIENT1 puis CLIENT2,on redemande une IP, maintenant que les baux iront dans la base :

Client 1 :

![](images/dhcp_p8_1.png)

Client 2 :

![](images/dhcp_p8_2.png)

Sur le SERVEUR :

Afficher les baux enregistrés dans MariaDB

![](images/dhcp_p8_3.png)

## Conclusion

Le serveur Kea distribue bien des adresses de la plage 192.168.10.100 à 192.168.10.200 aux deux clients. Le passage du stockage memfile à MariaDB fonctionne : les baux sont désormais enregistrés dans la base kea et consultables par requête SQL, ce qui facilite leur suivi et leur conservation.
