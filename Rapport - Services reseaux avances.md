# Rapport de TP : Services Réseaux Avancés

# TP 1 : Mise en place du protocole SSH

## Introduction

SSH (Secure Shell) permet d'administrer une machine à distance à travers un canal chiffré. Ce TP met en place un serveur OpenSSH sur une machine virtuelle Ubuntu, s'y connecte depuis un client Windows, remplace le mot de passe par une authentification par clés, puis utilise des tunnels SSH pour atteindre des services (Apache, MariaDB) qui ne sont pas exposés directement.

## 1. Installation de SSH


J'installe le serveur OpenSSH, puis je vérifie sa version :

```bash
sudo apt install openssh-server -y
sudo apt policy openssh-server
```

<img src="images/Screenshot 2026-11-18 214637.png" alt="Screenshot 2026-11-18 214637.png">

*Le paquet openssh-server est installé (version 1:10.2p1-2ubuntu3.8).*


J'active le service au démarrage :

```bash
sudo systemctl enable ssh
```

<img src="images/Screenshot 2026-11-18 213659.png" alt="Screenshot 2026-11-18 213659.png">

*Activation du service au démarrage avec « systemctl enable ssh ».*


Je démarre le service et je vérifie son état :

```bash
sudo systemctl start ssh
sudo systemctl status ssh
```

<img src="images/Screenshot 2026-11-18 214331.png" alt="Screenshot 2026-11-18 214331.png">

*Démarrage du service : le statut est « active (running) ».*

Je vérifie ensuite que le port 22 est ouvert :

```bash
sudo netstat -anp | grep -w 22
```


<img src="images/Pasted image 20261118220336.png" alt="Pasted image 20261118220336.png">

*Le serveur écoute bien sur le port 22, en IPv4 et en IPv6 (LISTEN).*


## 2. Connexion SSH depuis le client

Je relève l'adresse IP du serveur avec `ip a` :

```bash
ip a
```

<img src="images/Pasted image 20261118220942.png" alt="Pasted image 20261118220942.png">

*Adresse du serveur : 192.168.1.10 sur l'interface enp0s3, utilisée par le client pour se connecter.*


Depuis le client Windows, je me connecte au serveur (PowerShell) :

```powershell
ssh lamined@192.168.1.10
```

<img src="images/Pasted image 20261118221341.png" alt="Pasted image 20261118221341.png">

*Connexion depuis PowerShell : l'empreinte de l'hôte est acceptée à la première connexion, puis le mot de passe donne accès au serveur.*

> Remarque : l'adresse du serveur est attribuée dynamiquement (DHCP). Elle vaut 192.168.1.10 dans ce TP et 192.168.1.14 dans les TP suivants, car la VM a reçu une autre adresse entre-temps.

## 3. Configuration des clés SSH

### 3.1 Générer une paire de clés SSH sur la machine serveur

```bash
ssh-keygen -t ed25519
```

<img src="images/Pasted image 20261118221921.png" alt="Pasted image 20261118221921.png">

*Génération de la paire de clés ed25519 : une clé privée (id_ed25519) et une clé publique (id_ed25519.pub).*

### 3.2 Vérifier la présence du fichier

```bash
cd ~/.ssh
ls
```

<img src="images/Pasted image 20261118222441.png" alt="Pasted image 20261118222441.png">

*Le dossier ~/.ssh contient les deux clés et le fichier authorized_keys.*

### 3.3 Voir son contenu

```bash
cat ~/.ssh/id_ed25519.pub
```

<img src="images/Screenshot 2026-11-18 222430.png" alt="Screenshot 2026-11-18 222430.png">

### 3.4 Copier la clé publique du serveur sur le client

Le client étant ma machine Windows ne disposant pas de serveur SSH, la copie de la clé publique du serveur vers le client a été réalisée depuis le client plutôt que depuis le serveur ; le résultat est identique : la clé publique du serveur est présente sur le client.

```powershell
scp lamined@192.168.1.10:~/.ssh/id_ed25519.pub C:\Users\Dell
```

<img src="images/Pasted image 20261118224608.png" alt="Pasted image 20261118224608.png">

*Copie de la clé publique du serveur vers le client avec scp (108 octets transférés).*

### 3.5 Vérification de la présence du fichier sur le client

```powershell
dir C:\Users\DELL\id_ed25519.pub
```

<img src="images/Pasted image 20261118225537.png" alt="Pasted image 20261118225537.png">

*La clé publique est bien présente sur le client Windows.*

### 3.6 Vérification de la connexion sans mot de passe

L’authentification par clé se fait sur la machine qui reçoit la connexion : pour que le client Windows se connecte sans mot de passe au serveur, sa clé publique doit être enregistrée dans le fichier `authorized_keys` du serveur.

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh lamined@192.168.1.10 "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"
ssh lamined@192.168.1.10
```

La première commande ajoute la clé publique du client à `~/.ssh/authorized_keys` du serveur (en créant le dossier avec les bons droits : 700 pour `~/.ssh`, 600 pour `authorized_keys`). La seconde se connecte : plus aucun mot de passe n'est demandé.

<img src="images/Pasted image 20261118230917.png" alt="Pasted image 20261118230917.png">

*La clé publique du client est ajoutée à authorized_keys du serveur. La connexion suivante se fait sans demande de mot de passe.*


## 4. Tunnel SSH en ligne de commande

### 4.1 Les services à joindre : Apache et MariaDB

Apache :

```bash
sudo systemctl enable apache2
sudo systemctl start apache2
apache2 -v
sudo systemctl status apache2
```

<img src="images/Pasted image 20261119001308.png" alt="Pasted image 20261119001308.png">

*Apache2 est activé et démarré (version 2.4.66, statut « active (running) »).*



MariaDB :

```bash
sudo systemctl enable mariadb
sudo systemctl start mariadb
mariadb --version
sudo systemctl status mariadb
```

<img src="images/Pasted image 20261119001224.png" alt="Pasted image 20261119001224.png">

*MariaDB 11.8.6 est activé et démarré.*




### 4.2 Tunnel vers le site web

Sur le client Windows, je crée le tunnel :

```powershell
ssh -L 1024:127.0.0.1:80 lamined@192.168.1.10
```

L'option `-L 1024:127.0.0.1:80` relie le port local 1024 du client au port 80 de `127.0.0.1` **vu depuis le serveur**, c'est-à-dire au serveur Apache. Il suffit ensuite d'ouvrir `http://localhost:1024` dans le navigateur du client.

<img src="images/Screenshot 2026-11-18 232454.png" alt="Screenshot 2026-11-18 232454.png">

*Tunnel SSH : le port local 1024 du client est relié au port 80 du serveur (« ssh -L 1024:127.0.0.1:80 »).*



<img src="images/Screenshot 2026-11-18 233338.png" alt="Screenshot 2026-11-18 233338.png">

*La page par défaut d'Apache s'affiche sur localhost:1024 : elle arrive bien par le tunnel.*


### 4.3 Tunnel vers la base de données

Même principe pour MariaDB : le port local 3307 est relié au port 3306 du serveur (port par défaut de MariaDB), puis je me connecte à la base à travers ce tunnel :

```powershell
ssh -L 3307:127.0.0.1:3306 lamined@192.168.1.10
```

```powershell
mysql -h 127.0.0.1 -P 3307 -u lamined -p
```

```sql
SELECT @@hostname;
SHOW DATABASES;
```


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

VNC (Virtual Network Computing) affiche et contrôle à distance le bureau graphique d'une machine, grâce au protocole RFB. Chaque session graphique est identifiée par un numéro de display `:N`, et écoute sur le port TCP `5900 + N` (display `:1` pour le port 5901, display `:2` pour le port 5902).

Dans ce TP, j'ai installé le serveur **TigerVNC** avec le bureau **XFCE** sur la VM Ubuntu, je m'y suis connecté depuis le poste Windows avec **TigerVNC Viewer**, puis j'ai sécurisé la connexion avec un **tunnel SSH**. L'accès par navigateur (noVNC) fait l'objet du TP suivant.

Le sujet suppose le display `:1` et des fichiers dans `~/.vnc/`. Sur ma VM, ce n'était pas possible : le display `:1` est utilisé par le bureau GNOME, TigerVNC lit sa configuration dans `~/.config/tigervnc/`, et XFCE ne s'affiche pas correctement dans la session VNC sans réglage supplémentaire. Ces écarts, et la manière dont je les ai corrigés, sont détaillés dans le rapport.

## 1. Environnement de travail

| Élément | Détail |
|---|---|
| Serveur VNC | VM Ubuntu 26.04 (`lamined-VirtualBox`), adresse 192.168.1.14, bureau GNOME (Wayland) |
| Serveur utilisé | TigerVNC (`tigervnc-standalone-server`) et bureau XFCE |
| Session VNC | Display `:2`, port 5902, utilisateur `lamined` (et non `root`) |
| Client | Poste Windows, adresse 192.168.1.5, TigerVNC Viewer |
| Fichiers de configuration | `~/.config/tigervnc/xstartup` et `~/.config/tigervnc/passwd` |

# Partie 1 : installation et configuration du serveur VNC

## 2. Installation

Les commandes du sujet (mise à jour, TigerVNC et XFCE) sont :

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install tigervnc-standalone-server -y
sudo apt install xfce4 xfce4-goodies -y
```

XFCE est déjà installé sur la VM : `which startxfce4` renvoie `/usr/bin/startxfce4`.

## 3. Initialisation du serveur : le display :1 est occupé

Le sujet démarre le serveur avec `vncserver :1`. Sur ma VM, la commande échoue :

```bash
vncserver :1
vncserver :2
```

<img src="images/vnc2_01-display1-occupe.png" alt="vncserver :1 refusé (« X11 server is already running ») ; vncserver :2 démarre mais la session s'arrête aussitôt.">

*vncserver :1 refusé (« X11 server is already running ») ; vncserver :2 démarre mais la session s'arrête aussitôt.*

Deux problèmes apparaissent. Le display `:1` est déclaré déjà utilisé, et la session `:2` démarre puis s'arrête (`exited too early`) : j'y reviens au point 4.

Pour comprendre le premier, j'ai listé les sockets X11 de la machine :

```bash
sudo ss -xlnp | grep -E 'X1|X11-unix'
```

<img src="images/vnc2_02-display1-gnome.png" alt="Les sockets X0 et X1 sont tenus par Xwayland et gnome-shell : le bureau GNOME occupe les displays :0 et :1.">

*Les sockets X0 et X1 sont tenus par Xwayland et gnome-shell : le bureau GNOME occupe les displays :0 et :1.*

Les sockets `X0` et `X1` appartiennent à `Xwayland` (pid 3406) et à `gnome-shell` (pid 3004), c'est-à-dire à ma session GNOME ouverte. Le display `:1` n'est pas libre, et supprimer des fichiers dans `/tmp` n'y change rien. J'utilise donc le display **`:2`**, soit le **port 5902**, pour tout le TP.

## 4. Le fichier de démarrage `xstartup`

Le fichier `xstartup` indique à TigerVNC quel bureau lancer dans la session. Le sujet propose :

```bash
#!/bin/bash
xrdb $HOME/.Xresources
startxfce4 &
```

Avec cette version, la session s'arrêtait immédiatement (capture précédente) : le script se termine sans qu'aucun bureau ne reste attaché à la session. Sur cette version de TigerVNC, il faut de plus éditer le fichier dans `~/.config/tigervnc/xstartup` et non dans `~/.vnc/xstartup`.

En voulant le rendre exécutable, j'ai rencontré une erreur de droits :

```bash
chmod +x ~/.config/tigervnc/xstartup
```

<img src="images/vnc2_03-xstartup-permission.png" alt="chmod refusé (« Operation not permitted »), puis sudo su qui ne règle rien : le chemin ~ pointe alors vers /root.">

*chmod refusé (« Operation not permitted »), puis sudo su qui ne règle rien : le chemin ~ pointe alors vers /root.*

Le refus montre que le fichier n'appartient pas à `lamined`. Passer en `root` avec `sudo su` ne sert à rien : `~` désigne alors `/root`, qui ne contient pas ce fichier. Je vérifie le propriétaire du dossier :

```bash
ls -la ~/.config/tigervnc
sudo chown -R lamined:lamined ~/.config/tigervnc
```

<img src="images/vnc2_04-xstartup-chown.png" alt="xstartup appartenait à root ; sudo chown rend le dossier à lamined, puis le fichier est réécrit.">

*xstartup appartenait à root ; sudo chown rend le dossier à lamined, puis le fichier est réécrit.*

Le fichier `xstartup` appartenait à `root` (il avait été créé lors d'un essai précédent avec des droits administrateur). Après le `chown`, je le réécris avec `exec` à la place de `&` :

```bash
#!/bin/bash
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
[ -r $HOME/.Xresources ] && xrdb $HOME/.Xresources
exec startxfce4
```

`exec` remplace le script par le bureau : la session reste vivante tant que XFCE tourne. Les deux lignes `unset` évitent que la session VNC se branche sur le bus de session du bureau GNOME. Le test `[ -r ... ]` supprime l'avertissement sur `.Xresources`, qui n'existe pas.

## 5. Démarrage de la session

```bash
vncserver :2
vncserver -list
ss -tlnp | grep 5902
```

<img src="images/vnc2_05-session-2.png" alt="Session VNC :2 démarrée (port 5902) ; par défaut elle n'écoute que sur 127.0.0.1.">

*Session VNC :2 démarrée (port 5902) ; par défaut elle n'écoute que sur 127.0.0.1.*

La session `:2` est active (processus `Xtigervnc`). Le mot de passe VNC est enregistré dans `~/.config/tigervnc/passwd`. Par défaut, TigerVNC n'écoute que sur `127.0.0.1` et `[::1]` : le poste Windows ne pourrait pas s'y connecter directement.

## 6. Ouverture au réseau

Pour la connexion directe (Partie 2), je relance la session en autorisant les connexions venant du réseau :

```bash
vncserver -kill :2
vncserver -localhost no :2
ss -tlnp | grep 5902
sudo ufw status
```

<img src="images/vnc2_06-ouverture-reseau.png" alt="Avec -localhost no, le port 5902 écoute sur 0.0.0.0 ; le pare-feu ufw est inactif.">

*Avec -localhost no, le port 5902 écoute sur 0.0.0.0 ; le pare-feu ufw est inactif.*

Le port 5902 écoute maintenant sur `0.0.0.0` (toutes les interfaces). Le pare-feu `ufw` est **inactif**, donc aucune règle n'est nécessaire (`ufw allow 5902/tcp` répond que la règle existe déjà).

# Partie 2 : connexion depuis le poste Windows

## 7. Client VNC

Le sujet cite RealVNC Viewer, TigerVNC Viewer et Remmina. Mon essai d'installation de RealVNC Viewer avec `winget` a échoué :

```powershell
winget install RealVNC.VNCViewer
```

<img src="images/vnc2_07-winget-404.png" alt="winget : le paquet est trouvé mais le téléchargement renvoie une erreur 404.">

*winget : le paquet est trouvé mais le téléchargement renvoie une erreur 404.*

`winget` connaît bien le paquet, mais le fichier à télécharger n'existe plus à l'adresse indiquée (`Not found (404)`) : le problème vient du paquet et non de ma machine. J'ai donc utilisé **TigerVNC Viewer**, qui fait partie des clients cités par le sujet.

## 8. Connexion au serveur

Avant de lancer le client, je vérifie depuis Windows que le port du serveur est joignable :

```powershell
Test-NetConnection 192.168.1.14 -Port 5902
```

<img src="images/vnc2_08a-test-port-ouvert.png" alt="Le port 5902 de 192.168.1.14 répond depuis Windows (TcpTestSucceeded : True).">

*Le port 5902 de 192.168.1.14 répond depuis Windows (TcpTestSucceeded : True).*

Le test réussit (`TcpTestSucceeded : True`) : le serveur est joignable directement depuis le poste Windows, ce qui sera à comparer avec le résultat de la Partie 3, une fois l'accès direct fermé.

Dans TigerVNC Viewer, le champ *Serveur VNC* contient l'adresse du serveur et le port. Dans ce client, la notation `192.168.1.14::5902` désigne directement le port 5902 (c'est équivalent à `192.168.1.14:2`).

<img src="images/vnc2_08-connexion-tigervnc.png" alt="TigerVNC Viewer : connexion à 192.168.1.14::5902.">

*TigerVNC Viewer : connexion à 192.168.1.14::5902.*

Après saisie du mot de passe VNC, la connexion s'établit (le titre de la fenêtre indique `lamined-VirtualBox:2 (lamined)`), mais l'écran reste **noir** :

<img src="images/vnc2_09-ecran-noir.png" alt="Connexion établie mais écran noir : aucun bureau ne s'affiche.">

*Connexion établie mais écran noir : aucun bureau ne s'affiche.*

## 9. Résolution de l'écran noir

La connexion fonctionne (réseau, mot de passe, serveur) : c'est XFCE qui ne s'affiche pas dans la session. Dans la session, les processus `xfce4-session` et `xfce4-panel` tournaient, mais ni le gestionnaire de fenêtres `xfwm4` ni `xfdesktop` (fond d'écran et icônes). J'ai lancé `xfdesktop` à la main dans la session :

```bash
export DISPLAY=:2
xfdesktop &
```

<img src="images/vnc2_10-xfdesktop-wayland.png" alt="xfdesktop signale un compositeur Wayland sans protocole Layer Shell.">

*xfdesktop signale un compositeur Wayland sans protocole Layer Shell.*

`xfdesktop` se plaint que « le compositeur Wayland ne prend pas en charge le protocole Layer Shell » : il cherche à s'afficher via Wayland, donc via le bureau GNOME de la VM, au lieu du serveur X de la session VNC. Je le relance en forçant le mode X11 :

```bash
env | grep -E 'WAYLAND|XDG_SESSION_TYPE|GDK_BACKEND'
pkill xfdesktop
GDK_BACKEND=x11 xfdesktop &
```

<img src="images/vnc2_11-test-gdk-x11.png" alt="Avec GDK_BACKEND=x11, xfdesktop ne signale plus d'erreur Wayland (seule l'image de fond manque).">

*Avec GDK_BACKEND=x11, xfdesktop ne signale plus d'erreur Wayland (seule l'image de fond manque).*

Cette fois, l'erreur Wayland disparaît. Il reste seulement un message sur l'image de fond d'écran, introuvable : le fichier `xubuntu-wallpaper.png` n'existe pas sur ma VM (Ubuntu avec GNOME, et non Xubuntu). C'est purement esthétique.

<img src="images/vnc2_12-icones-sans-barre.png" alt="Les icônes du bureau XFCE apparaissent dans la session VNC (fond noir, sans barre).">

*Les icônes du bureau XFCE apparaissent dans la session VNC (fond noir, sans barre).*

Les icônes (Répertoire personnel, Corbeille, Système de fichiers) apparaissent enfin dans la session VNC. Pour que tout XFCE démarre ainsi, sans commande manuelle, je force le mode X11 dans `xstartup` :

```bash
#!/bin/bash
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
unset WAYLAND_DISPLAY
export XDG_SESSION_TYPE=x11
export GDK_BACKEND=x11
export XDG_CURRENT_DESKTOP=XFCE
export XDG_SESSION_DESKTOP=xfce
[ -r $HOME/.Xresources ] && xrdb $HOME/.Xresources
exec dbus-launch --exit-with-session startxfce4
```

`dbus-launch` fournit à XFCE son propre bus de session. Je rends le fichier exécutable et je relance la session :

```bash
chmod +x ~/.config/tigervnc/xstartup
vncserver -kill :2
vncserver -localhost no :2
vncserver -list
```

<img src="images/vnc2_13-xstartup-final.png" alt="xstartup final et relance de la session VNC :2.">

*xstartup final et relance de la session VNC :2.*

Après reconnexion, le bureau XFCE complet s'affiche : barre de tâches en haut avec le menu Applications, l'heure et l'utilisateur, barre d'outils en bas (terminal, fichiers, navigateur) et icônes du bureau.

<img src="images/vnc2_14-bureau-xfce.png" alt="Bureau XFCE de la VM, affiché dans TigerVNC Viewer sous Windows.">

*Bureau XFCE de la VM, affiché dans TigerVNC Viewer sous Windows.*

## 10. Test de la connexion

Pour vérifier que l'on pilote bien la VM, j'ouvre un terminal dans la session distante :

```bash
hostname && ip -4 a show enp0s3
```

<img src="images/vnc2_15-test-terminal.png" alt="Terminal ouvert dans la session VNC : hostname lamined-VirtualBox et adresse 192.168.1.14.">

*Terminal ouvert dans la session VNC : hostname lamined-VirtualBox et adresse 192.168.1.14.*

Le terminal affiche `lamined-VirtualBox` et l'adresse `192.168.1.14` : le bureau affiché sous Windows est bien celui de la VM Ubuntu, et les applications (terminal, gestionnaire de fichiers) s'y lancent normalement.

# Partie 3 : sécurisation avec un tunnel SSH

Avec la méthode d'authentification `VncAuth` utilisée ici, VNC ne chiffre pas les données échangées : seul l'échange du mot de passe est protégé (la capture de la section 14 le confirme). Le tunnel SSH chiffre toute la connexion, et permet en plus de ne plus exposer le port VNC sur le réseau.

## 11. Fermeture de l'accès direct

Je relance la session en ne l'autorisant plus que depuis la machine elle-même :

```bash
vncserver -kill :2
vncserver -localhost yes :2
ss -tlnp | grep 5902
```

<img src="images/vnc2_16-fermeture-acces-direct.png" alt="Session :2 relancée avec -localhost yes : le port 5902 n'écoute plus que sur 127.0.0.1.">

*Session :2 relancée avec -localhost yes : le port 5902 n'écoute plus que sur 127.0.0.1.*

Le port 5902 écoute maintenant sur `127.0.0.1` et `[::1]` seulement. Je le vérifie depuis Windows :

```powershell
Test-NetConnection 192.168.1.14 -Port 5902
```

<img src="images/vnc2_17-test-port-ferme.png" alt="Le ping répond mais la connexion TCP au port 5902 échoue (TcpTestSucceeded : False).">

*Le ping répond mais la connexion TCP au port 5902 échoue (TcpTestSucceeded : False).*

La VM répond au ping (`PingSucceeded : True`), mais la connexion TCP au port 5902 échoue (`TcpTestSucceeded : False`) : le serveur VNC n'est plus joignable directement, contrairement au test de la Partie 2 où le même port répondait.

## 12. Création du tunnel

Sur le poste Windows, dans PowerShell :

```powershell
ssh -L 5902:localhost:5902 lamined@192.168.1.14
```

<img src="images/vnc2_18-tunnel-ssh.png" alt="Création du tunnel SSH : le port local 5902 est redirigé vers le port 5902 de la VM.">

*Création du tunnel SSH : le port local 5902 est redirigé vers le port 5902 de la VM.*

L'option `-L 5902:localhost:5902` ouvre le port local 5902 sur Windows et redirige tout ce qui y arrive, à travers la connexion SSH, vers `localhost:5902` **du point de vue du serveur**, c'est-à-dire vers le serveur VNC. La session SSH s'ouvre sans demander de mot de passe : l'authentification se fait par clé publique, celle configurée au TP 1. La fenêtre doit rester ouverte tant que l'on utilise le tunnel.

## 13. Connexion à travers le tunnel

Dans TigerVNC Viewer, je ne saisis plus l'adresse de la VM, mais l'adresse locale :

<img src="images/vnc2_21-viewer-localhost.png" alt="TigerVNC Viewer : connexion à localhost::5902, donc à l'entrée du tunnel.">

*TigerVNC Viewer : connexion à localhost::5902, donc à l'entrée du tunnel.*

Après saisie du mot de passe VNC, le bureau XFCE s'affiche : c'est la même session que dans la Partie 2, mais le flux passe maintenant par le tunnel.

<img src="images/vnc2_21a-bureau-tunnel.png" alt="Bureau XFCE affiché dans TigerVNC Viewer à travers le tunnel SSH.">

*Bureau XFCE affiché dans TigerVNC Viewer à travers le tunnel SSH.*

## 14. Vérification du passage par SSH

**Côté serveur, journal SSH.** La connexion du tunnel apparaît dans le journal :

```bash
sudo journalctl -u ssh -n 20 --no-pager
ss -tnp | grep -E ':22 |:5902'
```

<img src="images/vnc2_19-journal-ssh.png" alt="Journal SSH : « Accepted publickey for lamined from 192.168.1.5 port 59945 ».">

*Journal SSH : « Accepted publickey for lamined from 192.168.1.5 port 59945 ».*

La dernière entrée du journal est `Accepted publickey for lamined from 192.168.1.5 port 59945`, à 01:09:17. Le premier `ss` montre une connexion SSH établie depuis ce même port :

<img src="images/vnc2_20-ss-ssh.png" alt="Connexion SSH établie entre 192.168.1.14:22 et 192.168.1.5:59945 (la session du tunnel).">

*Connexion SSH établie entre 192.168.1.14:22 et 192.168.1.5:59945 (la session du tunnel).*

Le port source `59945` est le même dans le journal et dans `ss` : c'est la session du tunnel. Les deux autres connexions sont d'anciennes sessions SSH.

**Côté serveur, connexion VNC.** Le viewer étant connecté, `ss` montre où arrive la connexion VNC :

```bash
ss -tnp | grep 5902
```

<img src="images/vnc2_22-ss-vnc-etabli.png" alt="La connexion vers Xtigervnc vient de 127.0.0.1 : elle est relayée par sshd, et non envoyée depuis Windows.">

*La connexion vers Xtigervnc vient de 127.0.0.1 : elle est relayée par sshd, et non envoyée depuis Windows.*

La connexion vers `Xtigervnc` (pid 30704) vient de `127.0.0.1` : c'est le serveur SSH, local à la VM, qui relaie le trafic. Elle ne vient pas de l'adresse 192.168.1.5 du poste Windows, ce qui prouve que le flux passe par le tunnel.

**Côté Windows.** Le même constat est visible dans `netstat` :

```powershell
netstat -ano | findstr 5902
```

<img src="images/vnc2_23-netstat-etabli.png" alt="netstat : le port 5902 local est ouvert par ssh (LISTENING) et le viewer y est connecté (ESTABLISHED).">

*netstat : le port 5902 local est ouvert par ssh (LISTENING) et le viewer y est connecté (ESTABLISHED).*

Le port local 5902 est en écoute, ouvert par le processus `ssh` (pid 1760), et une connexion `ESTABLISHED` relie le viewer (pid 21356) à ce port local `[::1]:5902`. Le viewer ne parle donc qu'à l'entrée du tunnel, et les données circulent chiffrées dans la connexion SSH. Cette preuve est plus fiable que l'affichage du bureau seul, qui ne dit pas par où passe le trafic.

**Côté client, informations de connexion.** Dans TigerVNC Viewer, la touche `F8` ouvre un menu, puis *Informations de connexion…* affiche les détails de la session :

<img src="images/vnc2_23a-infos-connexion.png" alt="Informations de la connexion VNC : hôte localhost, port 5902, méthode de sécurité VncAuth.">

*Informations de la connexion VNC : hôte localhost, port 5902, méthode de sécurité VncAuth.*

Deux lignes sont à retenir :

- **Hôte : localhost, port 5902** : le viewer ne contacte pas la VM, mais l'entrée du tunnel sur le poste Windows ;
- **Méthode de sécurité : VncAuth** : VNC ne fournit ici aucun chiffrement des données (écran, clavier, souris). Le chiffrement vient donc uniquement du tunnel SSH, qui encapsule le flux.

Les autres informations (protocole RFB 3.8, encodage Tight, affichage 1280 × 701) décrivent le fonctionnement normal de la session.

## 15. Difficultés rencontrées

| Problème | Cause | Solution |
|---|---|---|
| `A X11 server is already running for display :1` | Le bureau GNOME (Xwayland, gnome-shell) occupe les displays `:0` et `:1` | Utiliser le display `:2`, donc le port 5902 |
| Session arrêtée aussitôt (`exited too early`) | Le script `xstartup` se terminait sans bureau actif | `exec startxfce4` à la place de `startxfce4 &` |
| `chmod: Operation not permitted` sur `xstartup` | Fichier appartenant à `root` (essai précédent) | `sudo chown -R lamined:lamined ~/.config/tigervnc` |
| Fichier de configuration introuvable dans `~/.vnc` | Cette version de TigerVNC utilise `~/.config/tigervnc/` | Éditer `xstartup` dans ce dossier |
| `winget` : erreur 404 pour RealVNC Viewer | Le lien de téléchargement du paquet n'existe plus | Utiliser TigerVNC Viewer (client cité dans le sujet) |
| Connexion réussie mais écran noir | XFCE cherchait à s'afficher via Wayland (le bureau GNOME) | `unset WAYLAND_DISPLAY`, `XDG_SESSION_TYPE=x11` et `GDK_BACKEND=x11` dans `xstartup`, avec `dbus-launch` |
| Fond d'écran noir, message sur `xubuntu-wallpaper.png` | Image de fond absente (Ubuntu GNOME, pas Xubuntu) | Sans conséquence ; choisir un fond depuis les paramètres du bureau |

## Conclusion

Le serveur TigerVNC et le bureau XFCE fonctionnent sur la VM, et le bureau s'affiche sur le poste Windows avec TigerVNC Viewer. Les écarts avec le sujet ont tous la même origine : ma VM est un Ubuntu récent avec un bureau GNOME sous Wayland, alors que le sujet suppose un serveur plus ancien ou sans interface. Il a fallu utiliser le display `:2`, le dossier `~/.config/tigervnc/`, et forcer XFCE en mode X11 dans `xstartup`.

En passant par le tunnel SSH (`localhost::5902`), le trafic VNC est chiffré. Le port VNC n'est plus joignable directement depuis le réseau (`TcpTestSucceeded : False`), et les journaux comme `netstat` montrent que la connexion arrive au serveur depuis `127.0.0.1`, relayée par SSH. Ce TP m'a surtout appris à diagnostiquer un affichage vide en regardant ce que lancent réellement les processus de la session, plutôt que de se contenter du message « service actif ».

---

# TP 4 : Mise en Place d'un Accès noVNC pour le Contrôle à Distance via un Navigateur Web

## Introduction

noVNC est un client VNC écrit en JavaScript : il permet d'accéder au bureau d'une machine depuis un simple navigateur, sans rien installer côté client. Il s'appuie sur **websockify**, qui traduit les WebSockets du navigateur en TCP pour le serveur VNC. Ce TP installe noVNC et websockify, relie le tout à la session VNC du TP 3, puis sécurise l'accès avec un tunnel SSH et crée des services pour un démarrage automatique.

## 1. Environnement de travail

| Élément | Détail |
|---|---|
| Serveur | VM Ubuntu 26.04 (`lamined-VirtualBox`), adresse 192.168.1.14 |
| Session VNC | Display `:2`, port 5902 (créée au TP 3, bureau XFCE) |
| noVNC | Dépôt GitHub cloné dans `/opt/noVNC` |
| Websockify | Paquet Ubuntu (`/usr/bin/websockify`) |
| Port web | 6080 (page noVNC et passerelle WebSocket) |
| Client | Navigateur du poste Windows (192.168.1.5) |

Les valeurs du sujet (display `:1`, port 5901) sont remplacées par celles de ma VM : le display `:1` est utilisé par le bureau GNOME (voir TP 3), donc tout le TP utilise le port **5902**.

## Étape 1 : installation de noVNC et de Websockify

### 1.1 Git et dépôt noVNC

```bash
sudo apt install git -y
cd /opt
sudo git clone https://github.com/novnc/noVNC.git
cd /opt/noVNC
ls
```

<img src="images/novnc2_01-install-git.png" alt="Installation de git.">

*Installation de git.*

<img src="images/novnc2_02-clone-noVNC.png" alt="Clonage du dépôt noVNC dans /opt/noVNC et contenu du dossier.">

*Clonage du dépôt noVNC dans /opt/noVNC et contenu du dossier.*

Le dépôt est cloné dans `/opt/noVNC`. On y trouve notamment `vnc.html` (la page du client), `app` et `core` (le code JavaScript) et `utils` (qui contient le script de lancement `novnc_proxy`).

### 1.2 Websockify

Le sujet installe websockify avec `pip3`. Sur les Ubuntu récents, `pip3` refuse d'installer des paquets dans le Python du système (erreur *externally-managed-environment*) : j'utilise donc le paquet de la distribution.

```bash
sudo apt install websockify -y
websockify --version
```

<img src="images/novnc2_03-websockify-version.png" alt="websockify --version : l'option n'existe pas, mais la commande est bien installée.">

*websockify --version : l'option n'existe pas, mais la commande est bien installée.*

La commande `websockify --version` répond `no such option: --version` : cette version de websockify n'a pas d'option `--version`. L'aide qui s'affiche prouve pourtant que le programme est installé. Le lancement de noVNC (étape 3) le confirme : il affiche `Using installed websockify at /usr/bin/websockify`.

## Étape 2 : session VNC

noVNC a besoin d'un serveur VNC auquel se connecter. Je réutilise la session `:2` du TP 3, lancée avec `-localhost yes` et le `xstartup` corrigé (XFCE en mode X11). Comme noVNC tourne sur la même machine, une session qui n'écoute qu'en local suffit :

```bash
vncserver -list
```

La session `:2` (port 5902, processus `Xtigervnc`) est visible en haut de la capture suivante.

## Étape 3 : lancer noVNC

### 3.1 Lancement de la passerelle

```bash
cd /opt/noVNC
./utils/novnc_proxy --vnc localhost:5902
```

<img src="images/novnc2_04-novnc-proxy.png" alt="novnc_proxy : serveur web et proxy WebSocket sur le port 6080, vers localhost:5902.">

*novnc_proxy : serveur web et proxy WebSocket sur le port 6080, vers localhost:5902.*

La sortie indique :

- `Listen on :6080` : le serveur écoute sur le port 6080 de toutes les interfaces ;
- `Web root: /opt/noVNC` : il sert les fichiers de noVNC (la page `vnc.html`) ;
- `proxying from :6080 to localhost:5902` : tout ce qui arrive sur le port 6080 est relayé vers le serveur VNC ;
- `No SSL/TLS support (no cert file)` : sans fichier de certificat (`self.pem`, l'avertissement du début), il n'y a pas de HTTPS. L'accès se fait en HTTP simple.

Le terminal reste occupé tant que la passerelle tourne (`Ctrl+C` pour l'arrêter). L'adresse affichée contient le nom de la machine (`lamined-VirtualBox`), que le poste Windows ne sait pas résoudre : j'utilise l'adresse IP du serveur.

Lors d'un relancement, la commande a échoué parce que je l'avais tapée depuis mon dossier personnel : le chemin `./utils/novnc_proxy` est relatif au dossier courant.

<img src="images/novnc2_08-proxy-mauvais-dossier.png" alt="Erreur « Aucun fichier ou dossier de ce nom » depuis ~, puis lancement réussi après cd /opt/noVNC.">

*Erreur « Aucun fichier ou dossier de ce nom » depuis ~, puis lancement réussi après cd /opt/noVNC.*

Après `cd /opt/noVNC`, la même commande démarre normalement.

### 3.2 Accès depuis le navigateur

Dans le navigateur de Windows, j'ouvre `http://192.168.1.14:6080/vnc.html` :

<img src="images/novnc2_05-page-novnc.png" alt="Page d'accueil noVNC (192.168.1.14:6080) avec le bouton Connecter.">

*Page d'accueil noVNC (192.168.1.14:6080) avec le bouton Connecter.*

La page propose un bouton **Connecter**. Une bannière rouge avertit que « lancer sans HTTPS n'est pas recommandé » : c'est la conséquence de l'absence de certificat vue plus haut. Après avoir saisi le mot de passe VNC, le bureau XFCE s'affiche dans le navigateur :

<img src="images/novnc2_06-bureau-navigateur.png" alt="Bureau XFCE de la VM affiché dans le navigateur grâce à noVNC.">

*Bureau XFCE de la VM affiché dans le navigateur grâce à noVNC.*

Le bureau est le même qu'avec TigerVNC Viewer, mais sans aucun logiciel installé côté client.

### 3.3 Règle de pare-feu

Pour que le port 6080 reste joignable si le pare-feu est activé, j'ajoute une règle :

```bash
sudo ufw allow 6080/tcp
```

<img src="images/novnc2_07-ufw-6080.png" alt="Règle ufw pour le port 6080/tcp (IPv4 et IPv6).">

*Règle ufw pour le port 6080/tcp (IPv4 et IPv6).*

Les règles sont mises à jour pour IPv4 et IPv6. Comme `ufw` est inactif sur cette VM (voir TP 3), la règle est enregistrée mais ne filtre rien pour le moment : l'accès fonctionnait d'ailleurs déjà avant son ajout.

## Étape 5 : sécuriser la connexion avec un tunnel SSH

Sans tunnel, le trafic entre le navigateur et le serveur circule en HTTP, donc en clair, et le port 6080 est ouvert à tout le réseau. Je crée un tunnel SSH sur le poste Windows :

```powershell
ssh -L 6080:localhost:6080 lamined@192.168.1.14
```

<img src="images/novnc2_09-tunnel-ssh-6080.png" alt="Tunnel SSH : le port local 6080 est redirigé vers le port 6080 de la VM.">

*Tunnel SSH : le port local 6080 est redirigé vers le port 6080 de la VM.*

Dans le navigateur, j'ouvre cette fois `http://localhost:6080/vnc.html` :

<img src="images/novnc2_10-bureau-localhost.png" alt="Bureau XFCE dans noVNC via le tunnel (localhost:6080).">

*Bureau XFCE dans noVNC via le tunnel (localhost:6080).*

Le bureau s'affiche à travers le tunnel, et la bannière rouge a disparu : le navigateur considère `localhost` comme une adresse sûre. Entre le navigateur et le serveur, les données circulent chiffrées dans la connexion SSH.

## Étape 6 : tests et vérification

### 6.1 Test des fonctionnalités

Dans la session noVNC ouverte par le tunnel, j'ouvre un terminal XFCE et je liste le dossier de noVNC :

```bash
ls /opt/noVNC
```

<img src="images/novnc2_11-terminal-localhost.png" alt="Terminal ouvert dans le bureau affiché par noVNC : ls /opt/noVNC.">

*Terminal ouvert dans le bureau affiché par noVNC : ls /opt/noVNC.*

Le clavier, la souris et les fenêtres répondent : le terminal affiche le contenu de `/opt/noVNC`, preuve que l'on pilote bien la VM depuis le navigateur.

### 6.2 Stabilité : démarrage automatique des services

Lancés à la main, la session VNC et la passerelle noVNC ne survivent pas à un redémarrage de la VM. Je crée donc deux services `systemd`. Le premier est un modèle (`@`) : le numéro placé après `@` indique le display.

```bash
vncserver -kill :2

sudo tee /etc/systemd/system/vncserver@.service > /dev/null <<'EOF'
[Unit]
Description=TigerVNC sur le display %i
After=network.target

[Service]
Type=forking
User=lamined
Group=lamined
WorkingDirectory=/home/lamined
ExecStartPre=-/usr/bin/vncserver -kill :%i
ExecStart=/usr/bin/vncserver -localhost yes :%i
ExecStop=/usr/bin/vncserver -kill :%i

[Install]
WantedBy=multi-user.target
EOF

sudo tee /etc/systemd/system/novnc.service > /dev/null <<'EOF'
[Unit]
Description=noVNC
After=network.target vncserver@2.service

[Service]
Type=simple
User=lamined
ExecStart=/opt/noVNC/utils/novnc_proxy --vnc localhost:5902 --listen 6080
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now vncserver@2 novnc
```

<img src="images/novnc2_12-services-systemd.png" alt="Création des services vncserver@.service et novnc.service, puis activation avec systemctl enable --now.">

*Création des services vncserver@.service et novnc.service, puis activation avec systemctl enable --now.*

Points importants :

- `User=lamined` : les services tournent sous mon compte et non en `root`, ce qui évite le problème de droits rencontré au TP 3.
- `ExecStartPre=-... -kill :%i` : avant de démarrer, on supprime une ancienne session du même display (le `-` devant la commande autorise l'échec si aucune session n'existe).
- `After=... vncserver@2.service` : noVNC ne démarre qu'après le serveur VNC.
- `Restart=on-failure` : la passerelle redémarre seule si elle s'arrête sur une erreur.
- `enable --now` : active les services au démarrage (`Created symlink ...` dans la sortie) et demande leur démarrage immédiat.

Le `vncserver -kill :2` du début affiche `which seems to be deadlocked. Using SIGKILL!` : la session ne répondait pas à l'arrêt normal et a été terminée de force, ce qui est sans conséquence puisque le service la recrée.

### 6.3 Premier démarrage : novnc.service en échec

```bash
systemctl status vncserver@2 novnc --no-pager
```

<img src="images/novnc2_13-novnc-service-failed.png" alt="Statut des services : novnc.service est en échec (status=1/FAILURE) peu après son lancement.">

*Statut des services : novnc.service est en échec (status=1/FAILURE) peu après son lancement.*

`novnc.service` est en état `failed` : le processus `novnc_proxy` s'est arrêté avec le code `status=1/FAILURE` au bout de 86 ms seulement. La sortie est tronquée (`Some lines were ellipsized`) et ne montre pas le message d'erreur lui-même. La session VNC, elle, a bien démarré : les messages `dbus-daemon` de l'utilisateur `lamined` visibles en haut de la capture montrent le bureau graphique qui se met en place.

La cause la plus probable est que le port 6080 était encore occupé par la passerelle lancée à la main aux étapes précédentes : deux processus ne peuvent pas écouter sur le même port. Je n'ai pas vérifié cette hypothèse dans le journal. Au lieu de corriger à la main, je redémarre la VM : cela libère le port et reproduit le démarrage automatique que l'on cherche justement à tester.

### 6.4 Test après redémarrage

```bash
sudo reboot
```

<img src="images/novnc2_14-reboot.png" alt="Redémarrage de la VM.">

*Redémarrage de la VM.*

Après le redémarrage, je me reconnecte en SSH et je vérifie l'état des deux services et les ports en écoute :

```bash
systemctl is-active vncserver@2 novnc
ss -tlnp | grep -E '5902|6080'
```

<img src="images/novnc2_15-services-apres-reboot.png" alt="Après redémarrage : les deux services sont actifs, Xtigervnc écoute sur le port 5902 et websockify sur le port 6080.">

*Après redémarrage : les deux services sont actifs, Xtigervnc écoute sur le port 5902 et websockify sur le port 6080.*

Les deux services sont `active` sans aucune intervention de ma part :

- **Port 5902** : `Xtigervnc` (pid 1517) écoute sur `127.0.0.1` et `[::1]` seulement, ce qui correspond à l'option `-localhost yes` du service ;
- **Port 6080** : `websockify` (pid 2003), lancé par `novnc_proxy`, écoute sur `0.0.0.0`, donc sur toutes les interfaces ;
- les numéros de processus bas (1517 et 2003) montrent que les deux ont démarré au boot de la machine.

Enfin, depuis le navigateur de Windows, `http://192.168.1.14:6080/vnc.html` donne de nouveau accès au bureau :

<img src="images/novnc2_16-bureau-apres-reboot.png" alt="Après redémarrage : le bureau XFCE est accessible dans le navigateur, avec une fenêtre de déverrouillage du trousseau de clés.">

*Après redémarrage : le bureau XFCE est accessible dans le navigateur, avec une fenêtre de déverrouillage du trousseau de clés.*

Le bureau s'affiche, avec une fenêtre « Unlock Login Keyring » (« le trousseau de clés n'a pas été déverrouillé à l'ouverture de la session »). La session VNC démarre seule au boot, sans connexion interactive avec mot de passe, donc le trousseau de clés du bureau n'est pas déverrouillé. Cette fenêtre est sans importance pour le TP : on peut simplement la fermer.

Les services VNC et noVNC démarrent donc automatiquement après un redémarrage, ce qui répond à la question de stabilité du sujet.

## Questions de réflexion

**1. Utilité de websockify**

Le navigateur ne parle pas TCP brut : il parle HTTP et WebSocket (un canal bidirectionnel qui reste ouvert). Le serveur VNC parle RFB (Remote Framebuffer) sur TCP. Websockify joue le rôle de traducteur entre les deux : WebSocket vers TCP dans un sens, TCP vers WebSocket dans l'autre. Il sert aussi la page noVNC elle-même (`Web root: /opt/noVNC` dans la sortie du lancement).

**2. noVNC contre les clients VNC standards**

noVNC fonctionne dans le navigateur (JavaScript, HTML5), sans rien installer, et passe par websockify. Un client standard (RealVNC, TigerVNC Viewer) est un logiciel à installer, qui se connecte en RFB directement sur TCP, sans websockify.

**3. noVNC contre une application VNC native**

- *Avantages* : aucune installation, utilisable depuis tout appareil muni d'un navigateur, un seul port à ouvrir (6080).
- *Inconvénients* : websockify est un composant de plus à installer et maintenir ; l'affichage est moins fluide ; le copier-coller et les touches spéciales sont plus limités ; et sans certificat, le trafic circule en HTTP non chiffré (d'où l'avertissement de la bannière rouge et le recours au tunnel SSH), avec le port 6080 exposé sur le réseau.

## Difficultés rencontrées

| Problème | Cause | Solution |
|---|---|---|
| `bash: ./utils/novnc_proxy: Aucun fichier ou dossier de ce nom` | Commande lancée depuis `~` : le chemin `./utils/` est relatif au dossier courant | `cd /opt/noVNC` avant la commande, ou chemin complet `/opt/noVNC/utils/novnc_proxy` |
| `websockify: error: no such option: --version` | Cette version n'a pas d'option `--version` | Vérifier l'installation avec l'aide ou avec la sortie de `novnc_proxy` (`Using installed websockify`) |
| Bannière rouge « Lancer sans HTTPS n'est pas recommandé » | Aucun certificat (`self.pem` absent) : accès en HTTP | Passer par le tunnel SSH (`localhost`), ou fournir un certificat TLS |
| L'adresse affichée par `novnc_proxy` ne s'ouvre pas depuis Windows | Elle utilise le nom de la machine, que Windows ne résout pas | Utiliser l'adresse IP `192.168.1.14` |
| `pip3 install websockify` refusé sur Ubuntu récent | Python du système protégé (*externally-managed-environment*) | Installer le paquet avec `sudo apt install websockify` |
| `novnc.service` en échec (`status=1/FAILURE`) juste après `enable --now` | Cause probable : port 6080 encore occupé par la passerelle lancée à la main | Redémarrer la VM : les deux services démarrent ensuite correctement |
| Fenêtre « Unlock Login Keyring » dans le bureau après redémarrage | La session démarre au boot sans connexion interactive : le trousseau de clés n'est pas déverrouillé | Fermer la fenêtre, sans conséquence pour le TP |

## Conclusion

L'accès au bureau de la VM par navigateur fonctionne : noVNC, servi sur le port 6080, relaie les connexions du navigateur vers la session VNC du port 5902 grâce à websockify. Sans tunnel, l'accès se fait en HTTP non chiffré (`http://192.168.1.14:6080`), avec une bannière d'avertissement ; en passant par un tunnel SSH (`http://localhost:6080`), le trafic est chiffré entre le poste Windows et le serveur. Deux services `systemd` démarrent la session VNC et la passerelle avec la machine : après un redémarrage, ils sont actifs, les ports 5902 et 6080 sont en écoute et le bureau est de nouveau accessible dans le navigateur.

---

# TP 5 : Mise en place d'un serveur DHCP avec Kea et MariaDB

## Introduction

Dans un réseau, configurer à la main l'adresse IP, la passerelle et les DNS de chaque machine devient vite ingérable. Le protocole DHCP règle ce problème en distribuant automatiquement ces paramètres aux machines qui se connectent. Pendant ce TP, j'ai mis en place un serveur DHCP avec **Kea**, le serveur développé par l'ISC, puis je l'ai relié à une base **MariaDB** pour y enregistrer les baux.

Le travail comprenait cinq points :

- installer `kea-dhcp4-server` et configurer un sous-réseau avec un pool d'adresses et une réservation par adresse MAC ;
- valider la syntaxe de la configuration avec `kea-dhcp4 -t`, puis démarrer le service ;
- provoquer une demande d'adresse depuis un poste client et observer le cycle DORA ;
- vérifier que le poste dont la MAC est réservée reçoit toujours la même adresse ;
- stocker les baux dans MySQL (`kea-admin db-init`) et les interroger via l'API REST (`lease4-get-all`).

Ce rapport suit l'ordre dans lequel j'ai réellement travaillé. J'y ai gardé les erreurs rencontrées, car elles m'ont appris autant que les étapes réussies du premier coup.

## 1. Environnement de travail

Le TP a été réalisé avec VirtualBox et deux machines virtuelles.

| Élément | Détail |
|---|---|
| VM serveur | Ubuntu 26.04 (hôte `lamined-VirtualBox`) |
| Serveur DHCP | Kea DHCPv4 3.0.3 |
| Base de données | MariaDB 11.8.6 |
| VM cliente | Debian (hôte `lamined-debian`), MAC `08:00:27:39:44:CF` |
| Carte 1 du serveur (`enp0s3`) | Accès par pont, réservée à l'accès Internet |
| Carte 2 du serveur (`enp0s8`) | Réseau interne VirtualBox `intnet`, réseau du TP, MAC `08:00:27:CD:DF:21` |
| Carte 1 du client (`enp0s3`) | Réseau interne `intnet` |
| Carte 2 du client (`enp0s8`) | NAT, uniquement pour installer des paquets |

Plan d'adressage :

| Paramètre | Valeur |
|---|---|
| Sous-réseau | 192.168.10.0/24 |
| Adresse du serveur / passerelle | 192.168.10.1 |
| Plage dynamique (pool) | 192.168.10.100 à 192.168.10.200 |
| Adresse réservée au client Debian | 192.168.10.50 (hors du pool) |
| Serveurs DNS distribués | 1.1.1.1 et 8.8.8.8 |
| Nom de domaine | glsi.local |
| Durée de bail | 3600 s (renouvellement à 900 s, rebind à 1800 s) |

## 2. Installation des paquets

J'ai installé en une seule commande le serveur Kea, MariaDB et l'outil d'administration de la base de Kea :

```bash
sudo apt install kea-dhcp4-server mariadb-server kea-admin -y
```

<img src="images/dhcp_kea_01-installation-paquets.png" alt="Installation de Kea, de MariaDB et de kea-admin.">

*Installation de Kea, de MariaDB et de kea-admin.*

La version installée de Kea est la 3.0.3 :

```bash
kea-dhcp4 -V
```

<img src="images/dhcp_kea_02-version-kea.png" alt="Version de Kea (3.0.3) et backend de baux par défaut (memfile).">

*Version de Kea (3.0.3) et backend de baux par défaut (memfile).*

Au premier démarrage, le service est actif, mais le journal affiche l'avertissement `DHCPSRV_NO_SOCKETS_OPEN` : la configuration par défaut ne déclare aucune interface d'écoute, donc Kea ne sert personne pour l'instant. Par défaut, il enregistre aussi ses baux dans un fichier CSV (backend « memfile »).

```bash
sudo systemctl status kea-dhcp4-server
```

<img src="images/dhcp_kea_03-premier-demarrage.png" alt="Premier démarrage de Kea avec la configuration par défaut.">

*Premier démarrage de Kea avec la configuration par défaut.*

## 3. Préparation de la base de données MariaDB

### 3.1 Création de la base et de l'utilisateur

L'objectif est de remplacer le fichier CSV par une vraie base, que l'on peut interroger en SQL. J'ai créé une base `kea` et un utilisateur `kea` ayant tous les droits sur cette seule base :

```sql
CREATE DATABASE kea;
CREATE USER 'kea'@'localhost' IDENTIFIED BY 'passe123';
GRANT ALL ON kea.* TO 'kea'@'localhost';
FLUSH PRIVILEGES;
```

<img src="images/dhcp_kea_04-creation-base.png" alt="Création de la base kea et de l'utilisateur kea.">

*Création de la base kea et de l'utilisateur kea.*

### 3.2 Initialisation du schéma

L'outil `kea-admin` crée toutes les tables nécessaires à partir d'un script fourni avec Kea :

```bash
sudo kea-admin db-init mysql -u kea -p passe123 -n kea
```

<img src="images/dhcp_kea_05-db-init.png" alt="Initialisation du schéma : version 30.0.">

*Initialisation du schéma : version 30.0.*

Je vérifie ensuite la version du schéma :

```bash
sudo kea-admin db-version mysql -u kea -p passe123 -n kea
```

<img src="images/dhcp_kea_06-db-version.png" alt="Version du schéma de la base : 30.0.">

*Version du schéma de la base : 30.0.*

Enfin, je liste les tables créées dans la base `kea` : on y trouve notamment `lease4` (les baux IPv4), `hosts` (les réservations), `dhcp4_subnet` et `dhcp4_pool` (la configuration stockée en base), ainsi que `schema_version`.

```bash
mysql -u kea -ppasse123 kea -e "SHOW TABLES;"
```

<img src="images/dhcp_kea_06b-show-tables.png" alt="Tables créées dans la base kea par kea-admin db-init.">

*Tables créées dans la base kea par kea-admin db-init.*

### 3.3 Accès réseau à la base

J'ai modifié le paramètre `bind-address` dans `/etc/mysql/mariadb.conf.d/50-server.cnf`, puis redémarré MariaDB. Avec `ss`, on vérifie que le port 3306 écoute désormais sur toutes les interfaces :

```bash
sudo nano /etc/mysql/mariadb.conf.d/50-server.cnf
sudo systemctl restart mariadb
sudo ss -ltn | grep 3306
```

<img src="images/dhcp_kea_07-bind-address.png" alt="MariaDB écoute sur 0.0.0.0:3306.">

*MariaDB écoute sur 0.0.0.0:3306.*

> Remarque : écouter sur `0.0.0.0` expose la base à tout le réseau. C'est acceptable sur un réseau de TP isolé, mais en production il faut limiter `bind-address` à l'interface utile et restreindre l'utilisateur `kea` à une machine précise.

## 4. Configuration de Kea

### 4.1 Fichier de configuration

J'ai d'abord conservé une copie de la configuration d'origine (`kea-dhcp4.conf.old`), puis j'ai écrit ma propre configuration dans `/etc/kea/kea-dhcp4.conf` :

<img src="images/dhcp_kea_08-sauvegarde-config.png" alt="Sauvegarde de la configuration d'origine.">

*Sauvegarde de la configuration d'origine.*

Dans Kea 3.0, le support MySQL est fourni par une bibliothèque séparée. Il faut donc la déclarer dans `hooks-libraries` (`libdhcp_mysql.so`) avant de définir le `lease-database` de type `mysql`, qui pointe vers `127.0.0.1`. À ce stade, Kea écoutait encore sur `enp0s3`.

<img src="images/dhcp_kea_09-config-partie1.png" alt="Interfaces, hook MySQL et lease-database.">

*Interfaces, hook MySQL et lease-database.*
<img src="images/dhcp_kea_10-config-partie2.png" alt="Sous-réseau 192.168.10.0/24, pool et options.">

*Sous-réseau 192.168.10.0/24, pool et options.*

### 4.2 Droits sur le fichier

Le fichier contient le mot de passe de la base. Je l'ai donc rendu lisible uniquement par root et par le groupe `_kea`, utilisé par le service :

```bash
sudo chown root:_kea /etc/kea/kea-dhcp4.conf
sudo chmod 640 /etc/kea/kea-dhcp4.conf
ls -l /etc/kea/kea-dhcp4.conf
```

<img src="images/dhcp_kea_11-droits-config.png" alt="Droits du fichier : root:_kea, 640.">

*Droits du fichier : root:_kea, 640.*

### 4.3 Validation de la syntaxe

Avant chaque redémarrage, je fais vérifier le fichier par Kea avec l'option `-t`, qui lit la configuration sans lancer le service. Je le lance sous l'utilisateur `_kea` pour vérifier aussi que les droits du fichier sont suffisants :

```bash
sudo -u _kea kea-dhcp4 -t /etc/kea/kea-dhcp4.conf
```

<img src="images/dhcp_kea_12-test-config.png" alt="Validation de la configuration avec kea-dhcp4 -t.">

*Validation de la configuration avec kea-dhcp4 -t.*

Aucune ligne `ERROR` : le sous-réseau est chargé. Les deux `WARN` concernent le multi-threading et ne bloquent rien. En mode test, la base n'est pas ouverte, c'est pourquoi seul le backend `memfile` est listé.

## 5. Démarrage et vérification du backend MySQL

```bash
sudo systemctl enable kea-dhcp4-server
sudo systemctl restart kea-dhcp4-server
systemctl is-active kea-dhcp4-server
```

<img src="images/dhcp_kea_13-service-actif.png" alt="Service kea-dhcp4-server activé et actif.">

*Service kea-dhcp4-server activé et actif.*

Le journal confirme que Kea utilise bien MariaDB : la bibliothèque MySQL est chargée (`MYSQL_INIT_OK`), les backends disponibles sont `memfile` et `mysql`, et Kea ouvre la base `kea` avec l'utilisateur `kea`.

```bash
sudo journalctl -u kea-dhcp4-server -n 20 --no-pager
```

<img src="images/dhcp_kea_14-journal-mysql.png" alt="Journal de Kea : backend MySQL chargé, base kea ouverte.">

*Journal de Kea : backend MySQL chargé, base kea ouverte.*

## 6. Isolement du réseau du TP

### 6.1 Le problème

Jusque-là, l'interface `enp0s3` du serveur était en **accès par pont** : elle avait l'adresse 192.168.1.14, sur mon réseau réel. Or Kea sert le sous-réseau 192.168.10.0/24, qui n'existe sur aucune interface. De plus, un serveur DHCP de test branché sur un réseau partagé entre en concurrence avec le vrai serveur DHCP et peut perturber les autres appareils.

<img src="images/dhcp_kea_15-reseau-pont.png" alt="Enp0s3 en pont (192.168.1.14), aucune interface dans 192.168.10.0/24.">

*Enp0s3 en pont (192.168.1.14), aucune interface dans 192.168.10.0/24.*

### 6.2 La solution

J'ai gardé la carte 1 en pont pour l'accès à Internet et ajouté une **carte 2 en réseau interne** VirtualBox, nommée `intnet`. Elle apparaît dans le système sous le nom `enp0s8`, d'abord sans adresse IPv4.

<img src="images/dhcp_kea_16-vbox-serveur-carte1.png" alt="VM serveur : carte 1 en accès par pont.">

*VM serveur : carte 1 en accès par pont.*
<img src="images/dhcp_kea_17-vbox-serveur-carte2.png" alt="VM serveur : carte 2 en réseau interne « intnet ».">

*VM serveur : carte 2 en réseau interne « intnet ».*
<img src="images/dhcp_kea_18-enp0s8-sans-ip.png" alt="La nouvelle interface enp0s8 est présente, sans IPv4.">

*La nouvelle interface enp0s8 est présente, sans IPv4.*

Je lui ai donné l'adresse du serveur, 192.168.10.1/24, de façon permanente avec Netplan (fichier `/etc/netplan/60-intnet.yaml`) :

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      addresses: [192.168.10.1/24]
```

Je vérifie le contenu du fichier avec `cat` : l'interface `enp0s8` porte bien 192.168.10.1/24.

```bash
cat /etc/netplan/60-intnet.yaml
```

<img src="images/dhcp_kea_19a-netplan-contenu.png" alt="Contenu du fichier /etc/netplan/60-intnet.yaml.">

*Contenu du fichier /etc/netplan/60-intnet.yaml.*

Netplan exige des droits restrictifs sur ses fichiers (sinon il affiche un avertissement). Le fichier appartient à `root` et n'est lisible que par lui (`-rw-------`, soit 600) :

```bash
ls -l /etc/netplan/60-intnet.yaml
```

<img src="images/dhcp_kea_19b-netplan-droits.png" alt="Droits du fichier 60-intnet.yaml : root:root, 600, 82 octets.">

*Droits du fichier 60-intnet.yaml : root:root, 600, 82 octets.*

<img src="images/dhcp_kea_19-netplan.png" alt="Présence du fichier Netplan 60-intnet.yaml (la commande dhclient visible en bas, tapée par erreur sur le serveur, ne concerne que le client).">

*Présence du fichier Netplan 60-intnet.yaml (la commande dhclient visible en bas, tapée par erreur sur le serveur, ne concerne que le client).*

Enfin, dans `kea-dhcp4.conf`, j'ai remplacé l'interface d'écoute `enp0s3` par `enp0s8`. La capture ci-dessous réunit l'état des interfaces, la configuration et le journal : `enp0s8` porte 192.168.10.1/24 et Kea écoute bien sur cette interface.

<img src="images/dhcp_kea_20-config-enp0s8.png" alt="Enp0s8 en 192.168.10.1/24, configuration de Kea et écoute sur enp0s8.">

*Enp0s8 en 192.168.10.1/24, configuration de Kea et écoute sur enp0s8.*

## 7. Client Debian et premier bail

La VM cliente Debian doit être sur le même réseau interne. Au départ, sa carte 1 était par erreur en accès par pont (voir la partie sur les difficultés). Après correction (réseau interne `intnet`), elle a obtenu une adresse du serveur : **192.168.10.100**, la première du pool.

<img src="images/dhcp_kea_21-vbox-client-intnet.png" alt="VM cliente : carte 1 en réseau interne « intnet » (MAC 08:00:27:39:44:CF).">

*VM cliente : carte 1 en réseau interne « intnet » (MAC 08:00:27:39:44:CF).*
<img src="images/dhcp_kea_22-client-premier-bail.png" alt="La Debian reçoit 192.168.10.100.">

*La Debian reçoit 192.168.10.100.*

Le bail est bien enregistré en base, avec la MAC de la Debian et son nom d'hôte :

```bash
sudo mysql -u kea -ppasse123 kea -e "SELECT INET_NTOA(address) AS ip, HEX(hwaddr) AS mac, hostname FROM lease4;"
```

<img src="images/dhcp_kea_23-bail-100.png" alt="Bail 192.168.10.100 dans lease4, puis test de la configuration avec réservation et lancement de tcpdump.">

*Bail 192.168.10.100 dans lease4, puis test de la configuration avec réservation et lancement de tcpdump.*

## 8. Réservation par adresse MAC

J'ai relevé la MAC du client dans les paramètres VirtualBox de la Debian (`08:00:27:39:44:CF`) et ajouté une réservation dans le bloc `subnet4`. L'adresse `192.168.10.50` est volontairement **hors du pool** (.100 à .200) : Kea ne risque pas de la donner à une autre machine.

```json
"reservations": [
  {
    "hw-address": "08:00:27:39:44:cf",
    "ip-address": "192.168.10.50"
  }
]
```

<img src="images/dhcp_kea_24-reservation.png" alt="Bloc reservations dans kea-dhcp4.conf.">

*Bloc reservations dans kea-dhcp4.conf.*

Puis validation (`kea-dhcp4 -t`, visible sur la capture de la section précédente) et redémarrage :

```bash
sudo kea-dhcp4 -t /etc/kea/kea-dhcp4.conf
sudo systemctl restart kea-dhcp4-server
```

## 9. Observation du cycle DORA

### 9.1 Préparation du client

Sur la Debian, la commande `dhclient` n'était pas disponible :

<img src="images/dhcp_kea_25-dhclient-absent.png" alt="Dhclient introuvable sur la Debian.">

*Dhclient introuvable sur la Debian.*

J'ai installé le paquet `isc-dhcp-client`. Sur Debian, `/sbin` n'est pas dans le `PATH` d'un utilisateur normal : `which dhclient` ne montre rien, mais `sudo dhclient` fonctionne, car le binaire est `/sbin/dhclient`. J'ai ensuite demandé à NetworkManager de ne plus gérer l'interface du réseau interne et supprimé son adresse, pour que `dhclient` parte d'une interface sans IPv4 :

```bash
sudo apt install isc-dhcp-client -y
sudo nmcli device set enp0s3 managed no
sudo ip addr flush dev enp0s3
```

<img src="images/dhcp_kea_26-nmcli-managed-no.png" alt="Enp0s3 sans adresse IPv4, enp0s8 (NAT) pour Internet.">

*Enp0s3 sans adresse IPv4, enp0s8 (NAT) pour Internet.*

### 9.2 Côté serveur : capture du trafic

Sur le serveur, `tcpdump` capture les échanges DHCP (ports 67 et 68) sur l'interface du réseau interne :

```bash
sudo tcpdump -i enp0s8 -n port 67 or port 68
```

### 9.3 Côté client : demande d'adresse

```bash
sudo dhclient -v enp0s3
```

`dhclient` affiche les quatre étapes du cycle DORA, puis `bound to 192.168.10.50` : la Debian reçoit l'adresse **réservée**, et non plus 192.168.10.100.

<img src="images/dhcp_kea_27-dhclient-dora.png" alt="Cycle DORA côté client, adresse 192.168.10.50 obtenue.">

*Cycle DORA côté client, adresse 192.168.10.50 obtenue.*

| Étape | Émetteur → destinataire | Rôle |
|---|---|---|
| Discover | client (0.0.0.0) → broadcast | le client cherche un serveur DHCP |
| Offer | 192.168.10.1 → client | le serveur propose 192.168.10.50 |
| Request | client → broadcast | le client accepte l'offre |
| ACK | 192.168.10.1 → client | le serveur confirme, le bail commence |

La capture `tcpdump` du serveur montre les mêmes échanges : vers 18:19:55, un premier cycle complet (deux paires requête/réponse) attribue 192.168.10.50. Puis `dhclient -r` envoie un message de libération (paquet de 192.168.10.50 vers 192.168.10.1), et un nouveau cycle à 18:21:14 redonne la **même adresse** : la réservation est bien systématique. Dans `tcpdump`, les messages apparaissent comme « Request » et « Reply » : c'est le type BOOTP (requête du client, réponse du serveur) ; un outil comme Wireshark détaille en plus le type DHCP.

<img src="images/dhcp_kea_28-tcpdump.png" alt="Capture tcpdump sur le serveur : cycles DORA et libération.">

*Capture tcpdump sur le serveur : cycles DORA et libération.*

## 10. Vérification des baux en base

```bash
sudo mysql -u kea -ppasse123 kea -e "SELECT INET_NTOA(address) AS ip, HEX(hwaddr) AS mac, expire FROM lease4;"
```

La table `lease4` ne contient plus que le bail de 192.168.10.50 (MAC `0800273944CF`), qui expire à 19:21:14, soit 3600 secondes après le dernier renouvellement. Kea écrit donc désormais ses baux dans MariaDB, et non plus dans le fichier CSV.

<img src="images/dhcp_kea_29-lease4-reservation.png" alt="Bail 192.168.10.50 enregistré dans lease4.">

*Bail 192.168.10.50 enregistré dans lease4.*

## 11. Interrogation des baux via l'API REST

### 11.1 Activation des commandes sur les baux

Pour que Kea accepte des commandes, il lui faut un **socket de contrôle**. Pour qu'il comprenne `lease4-get-all`, il faut aussi charger la bibliothèque `libdhcp_lease_cmds.so`. Elle existe bien dans le répertoire des hooks. Je l'ai ajoutée **à côté** de la bibliothèque MySQL, sans la remplacer, sinon Kea perdrait l'accès à la base :

```json
"control-socket": {
  "socket-type": "unix",
  "socket-name": "/run/kea/kea4-ctrl-socket"
},

"hooks-libraries": [
  { "library": "/usr/lib/x86_64-linux-gnu/kea/hooks/libdhcp_mysql.so" },
  { "library": "/usr/lib/x86_64-linux-gnu/kea/hooks/libdhcp_lease_cmds.so" }
],
```

<img src="images/dhcp_kea_30-config-hooks-socket.png" alt="Configuration avec control-socket et les deux bibliothèques.">

*Configuration avec control-socket et les deux bibliothèques.*

La configuration est validée, puis le service redémarre sans erreur :

<img src="images/dhcp_kea_31-validation-hooks.png" alt="Présence de lease_cmds, validation de la configuration et service actif.">

*Présence de lease_cmds, validation de la configuration et service actif.*

Le socket `kea4-ctrl-socket` est créé dans `/run/kea/`, et le journal confirme `LEASE_CMDS_INIT_OK` (commandes de baux chargées) et l'ouverture de la base MySQL. Le paquet `kea-ctrl-agent` est disponible (version 3.0.3-1).

<img src="images/dhcp_kea_32-socket-journal.png" alt="Socket de contrôle créé, hooks chargés, paquet kea-ctrl-agent disponible.">

*Socket de contrôle créé, hooks chargés, paquet kea-ctrl-agent disponible.*

### 11.2 Installation de l'agent de contrôle

L'API REST passe par un programme à part, **kea-ctrl-agent**. Il reçoit les requêtes HTTP sur le port 8000 et les transmet à Kea par le socket de contrôle. À l'installation, il demande comment authentifier l'utilisateur `kea-api` : j'ai choisi `configured_password` pour définir moi-même le mot de passe.

```bash
sudo apt install kea-ctrl-agent
```

<img src="images/dhcp_kea_33-ctrl-agent-auth.png" alt="Choix de l'authentification de l'agent de contrôle.">

*Choix de l'authentification de l'agent de contrôle.*

### 11.3 Requête `lease4-get-all`

L'agent est actif et écoute sur `127.0.0.1:8000`. Il affiche un avertissement `CTRL_AGENT_IS_DEPRECATED` : dans Kea 3.0, l'agent de contrôle est déprécié, mais il fonctionne.

```bash
systemctl status kea-ctrl-agent
ss -tlnp | grep 8000
curl -s -u kea-api -X POST http://127.0.0.1:8000/ -H "Content-Type: application/json" -d '{"command":"lease4-get-all","service":["dhcp4"]}' | python3 -m json.tool
```

<img src="images/dhcp_kea_34-api-lease4-get-all.png" alt="Agent de contrôle actif et réponse de l'API : un bail trouvé.">

*Agent de contrôle actif et réponse de l'API : un bail trouvé.*

La réponse est cohérente avec tout ce qui précède : `"result": 0` indique que la commande a réussi, et l'unique bail actif est celui de la Debian (192.168.10.50, MAC `08:00:27:39:44:cf`, hostname `lamined-debian`), avec une durée de validité de 3600 s et l'état 0, c'est-à-dire actif.

## 12. Configuration finale de Kea (`/etc/kea/kea-dhcp4.conf`)

```json
{
  "Dhcp4": {
    "interfaces-config": {
      "interfaces": [ "enp0s8" ]
    },

    "control-socket": {
      "socket-type": "unix",
      "socket-name": "/run/kea/kea4-ctrl-socket"
    },

    "hooks-libraries": [
      { "library": "/usr/lib/x86_64-linux-gnu/kea/hooks/libdhcp_mysql.so" },
      { "library": "/usr/lib/x86_64-linux-gnu/kea/hooks/libdhcp_lease_cmds.so" }
    ],

    "lease-database": {
      "type": "mysql",
      "name": "kea",
      "user": "kea",
      "password": "passe123",
      "host": "127.0.0.1",
      "port": 3306
    },

    "valid-lifetime": 3600,
    "renew-timer": 900,
    "rebind-timer": 1800,

    "authoritative": true,

    "subnet4": [
      {
        "id": 1,
        "subnet": "192.168.10.0/24",
        "pools": [ { "pool": "192.168.10.100 - 192.168.10.200" } ],
        "option-data": [
          { "name": "routers", "data": "192.168.10.1" },
          { "name": "domain-name-servers", "data": "1.1.1.1, 8.8.8.8" },
          { "name": "domain-name", "data": "glsi.local" }
        ],
        "reservations": [
          {
            "hw-address": "08:00:27:39:44:cf",
            "ip-address": "192.168.10.50"
          }
        ]
      }
    ]
  }
}
```

## 13. Difficultés rencontrées

| Problème | Cause | Solution |
|---|---|---|
| Kea démarre mais ne sert personne (`NO_SOCKETS_OPEN`) | La configuration par défaut ne déclare aucune interface d'écoute | Déclarer l'interface dans `interfaces-config` |
| Aucune interface dans 192.168.10.0/24 | Le serveur n'avait que sa carte en pont (192.168.1.14) | Carte 2 en réseau interne `intnet`, IP 192.168.10.1 fixée avec Netplan, Kea sur `enp0s8` |
| La Debian ne pouvait pas recevoir d'adresse de Kea | Sa carte 1 était en accès par pont au lieu du réseau interne | Passage de la carte en réseau interne `intnet` |
| Après ajout de `lease_cmds`, risque de perdre la base | Dans Kea 3.0, MySQL est aussi une bibliothèque | Garder `libdhcp_mysql.so` et ajouter `libdhcp_lease_cmds.so` à côté |
| `dhclient` introuvable sur la Debian | Paquet absent par défaut, et `/sbin` hors du `PATH` de l'utilisateur | Installer `isc-dhcp-client`, utiliser `sudo dhclient` et retirer l'interface à NetworkManager |
| `kea-dhcp4 -t` ne liste que le backend memfile | En mode test, la base n'est pas ouverte | Vérifier avec le journal du vrai service (`mysql` apparaît) |
| Mot de passe de la base lisible dans la configuration | Droits par défaut du fichier | `chown root:_kea` et `chmod 640` |

<img src="images/dhcp_kea_35-vbox-client-pont-erreur.png" alt="Carte 1 de la Debian en accès par pont (état à corriger).">

*Carte 1 de la Debian en accès par pont (état à corriger).*

Ces épisodes m'ont fait comprendre pourquoi on isole un serveur DHCP de test : sur un réseau partagé, il entre en concurrence avec le vrai serveur DHCP et peut priver d'autres appareils de leur configuration réseau.

## Conclusion

Les objectifs du TP sont atteints. Kea distribue des adresses sur le sous-réseau 192.168.10.0/24, le client Debian reçoit toujours l'adresse qui lui est réservée (192.168.10.50), le cycle DORA est visible des deux côtés, les baux sont stockés dans MariaDB et on peut les consulter par l'API REST.

Par rapport à un serveur DHCP classique, Kea demande un peu plus de mise en place : configuration en JSON, base à initialiser, bibliothèques à charger, agent séparé pour l'API. En échange, il s'intègre bien mieux : les baux sont lisibles en SQL et le serveur se pilote par de simples requêtes HTTP, ce qui ouvre la porte à des scripts d'automatisation ou à un tableau de bord. Un point d'attention pour la suite : l'agent de contrôle est déprécié dans Kea 3.0, et les prochaines versions prévoient de s'en passer. La suite logique sera de remplacer les DNS publics par le serveur DNS du domaine `glsi.local`.

---

# TP 6 : Mise en place d'un serveur DNS avec BIND9

## Introduction

Le DNS traduit les noms que l'on retient (`www.glsi.local`) en adresses IP que les machines utilisent. Dans ce TP, j'ai installé **BIND9**, le serveur DNS de référence, sur la VM Ubuntu déjà utilisée pour le DHCP. Il joue deux rôles à la fois : serveur **faisant autorité** pour le domaine local `glsi.local`, et serveur **récursif** qui relaie les autres requêtes (par exemple `google.com`) vers des DNS publics.

Le travail comprenait six points :

- installer BIND9 et vérifier que le service écoute sur le port 53 ;
- définir les options du serveur (interfaces d'écoute, récursion, redirecteurs) ;
- déclarer et écrire la zone directe `glsi.local` et la zone inverse du réseau 192.168.1.0/24 ;
- faire utiliser ce serveur par la machine elle-même ;
- tester la résolution avec `nslookup` et `dig` ;
- valider les fichiers avec `named-checkconf` et `named-checkzone`.

Comme pour le TP précédent, ce rapport suit l'ordre réel du travail et garde l'erreur rencontrée en cours de route.

## 1. Environnement de travail

Le serveur DNS est la VM Ubuntu 26.04 (`lamined-VirtualBox`) du TP 5. Elle utilise ici son adresse sur le réseau en pont, 192.168.1.14 (carte `enp0s3`).

| Élément | Détail |
|---|---|
| Serveur DNS | BIND 9.20.24 (paquet `bind9` 1:9.20.24-1ubuntu0.5) |
| Adresse du serveur | 192.168.1.14 |
| Domaine | `glsi.local` |
| Zone inverse | `1.168.192.in-addr.arpa` (réseau 192.168.1.0/24) |
| Redirecteurs (forwarders) | 8.8.8.8 et 1.1.1.1 |

Enregistrements que le serveur doit fournir :

| Nom | Type | Valeur |
|---|---|---|
| `ns1.glsi.local` | A | 192.168.1.14 |
| `www.glsi.local` | A | 192.168.1.5 |
| `mail.glsi.local` | A | 192.168.1.14 |
| `client1.glsi.local` | A | 192.168.1.30 |
| `web.glsi.local` | CNAME | `www.glsi.local` |
| `glsi.local` | MX | priorité 10, `mail.glsi.local` |

## 2. Installation de BIND9

J'ai installé le serveur, les utilitaires de vérification (`named-checkconf`, `named-checkzone`) et la documentation :

```bash
sudo apt install bind9 bind9utils bind9-doc -y
```

<img src="images/dns_bind_01-installation-bind9.png" alt="Installation de bind9, bind9-utils et bind9-doc.">

*Installation de bind9, bind9-utils et bind9-doc.*

À la fin de l'installation, la clé `/etc/bind/rndc.key` est générée et le service `named` est activé au démarrage.

## 3. Vérification du service

```bash
systemctl status named
```

<img src="images/dns_bind_02-status-named.png" alt="Service named actif (running) et activé au démarrage.">

*Service named actif (running) et activé au démarrage.*

Le service est `active (running)`. Les lignes `network unreachable resolving './NS/IN'` indiquent que BIND a d'abord essayé de joindre les serveurs racine en IPv6, que la VM ne peut pas atteindre. Ce n'est pas bloquant. Les lignes `managed-keys-zone` montrent que la clé de confiance DNSSEC de la racine est bien initialisée.

Je contrôle ensuite les ports d'écoute :

```bash
ss -tulnp | grep 53
```

<img src="images/dns_bind_03-ports-ecoute.png" alt="Ports d'écoute : le port 53 est ouvert en UDP et en TCP sur les interfaces du serveur.">

*Ports d'écoute : le port 53 est ouvert en UDP et en TCP sur les interfaces du serveur.*

Avec la configuration par défaut, `named` écoute sur le port 53 (UDP et TCP) sur toutes les adresses de la machine : `127.0.0.1`, `192.168.1.14` et `192.168.10.1` (l'interface du réseau interne du TP 5). Quelques autres lignes sont retenues par le filtre `grep 53` sans être du DNS public : le port `953` en local est le canal de contrôle `rndc` de BIND, et `127.0.0.53` / `127.0.0.54` appartiennent au résolveur de `systemd-resolved`.

## 4. Configuration des options (`named.conf.options`)

Je me place dans `/etc/bind` et je garde une copie du fichier d'origine avant de le modifier. J'avais oublié `sudo` à ma première tentative de copie, d'où le message « Permission non accordée » : les fichiers de ce dossier appartiennent à `root`.

```bash
cd /etc/bind
sudo cp named.conf.options named.conf.options.old
sudo nano named.conf.options
```

<img src="images/dns_bind_04-sauvegarde-options.png" alt="Sauvegarde de named.conf.options (erreur sans sudo, puis copie réussie).">

*Sauvegarde de named.conf.options (erreur sans sudo, puis copie réussie).*

Contenu du fichier :

```
options {
    directory "/var/cache/bind";
    listen-on { 127.0.0.1; 192.168.1.14; };
    allow-query { localhost; 192.168.1.0/24; };

    recursion yes;
    allow-recursion { localhost; 192.168.1.0/24; };

    forwarders { 8.8.8.8; 1.1.1.1; };
    dnssec-validation auto;
};
```

| Directive | Rôle |
|---|---|
| `listen-on` | Adresses sur lesquelles BIND écoute : lui-même et son adresse sur le réseau local |
| `allow-query` | Machines autorisées à poser des questions : le serveur et le réseau 192.168.1.0/24 |
| `recursion yes` + `allow-recursion` | Le serveur sait résoudre des noms extérieurs, mais seulement pour le réseau local |
| `forwarders` | Les requêtes inconnues sont transmises à 8.8.8.8 puis 1.1.1.1 (les mêmes DNS que ceux distribués par Kea) |
| `dnssec-validation auto` | Vérification automatique des signatures DNSSEC |

> Remarque : limiter la récursion au réseau local est important. Un serveur qui accepterait la récursion pour tout Internet pourrait être utilisé par des tiers pour des attaques par amplification.

## 5. Déclaration et écriture des zones

### 5.1 Déclaration dans `named.conf.local`

Les zones sont déclarées dans `/etc/bind/named.conf.local`, en tant que zones « master » : ce serveur est la source de ces données. J'ai déclaré la zone directe `glsi.local` et la zone inverse `1.168.192.in-addr.arpa`.

<img src="images/dns_bind_05-named-conf-local.png" alt="Première version de named.conf.local : zones glsi.local et 1.168.192.in-addr.arpa.">

*Première version de named.conf.local : zones glsi.local et 1.168.192.in-addr.arpa.*

### 5.2 Zone directe : `db.glsi`

Le fichier de zone contient les enregistrements du domaine. Je l'ai placé dans un dossier dédié :

```bash
sudo mkdir -p /etc/bind/zones
sudo nano /etc/bind/zones/db.glsi
```

<img src="images/dns_bind_06-zone-db-glsi.png" alt="Fichier de zone directe zones/db.glsi.">

*Fichier de zone directe zones/db.glsi.*

```
$TTL    604800
@   IN SOA ns1.glsi.local. lamine.glsi.local. (
            2026101501 ;
            604800;
            86400;
            2419200;
            604800);

@   IN NS ns1.glsi.local.
ns1 IN A 192.168.1.14
www IN A 192.168.1.5
mail IN A 192.168.1.14
client1 IN A 192.168.1.30

web IN CNAME www

@   IN MX 10 mail.glsi.local.
```

Points à retenir :

- `$TTL 604800` : durée de conservation en cache par défaut, une semaine.
- L'enregistrement **SOA** décrit la zone : serveur principal (`ns1.glsi.local.`), contact (`lamine.glsi.local.`, soit `lamine@glsi.local`), puis le numéro de série `2026101501` (format date + numéro de version, à augmenter à chaque modification), le délai de rafraîchissement (604800 s), de nouvelle tentative (86400 s), d'expiration (2419200 s) et le TTL négatif (604800 s).
- `NS` désigne le serveur de noms de la zone, `A` associe un nom à une IPv4, `CNAME` crée un alias (`web` pointe vers `www`) et `MX` désigne le serveur de messagerie avec sa priorité.
- Les noms complets se terminent par un point (`ns1.glsi.local.`). Sans point, BIND ajoute automatiquement le nom de la zone.

### 5.3 Zone inverse

La zone inverse permet de retrouver un nom à partir d'une adresse IP. Son fichier, `/etc/bind/zones/db.inv`, est écrit sur le même modèle, avec des enregistrements `PTR` pour le réseau 192.168.1.0/24. Je le valide dans la partie 8.

## 6. Redémarrage du service et résolveur de la machine

```bash
sudo systemctl restart named
sudo systemctl status named
```

<img src="images/dns_bind_07-restart-named.png" alt="Redémarrage de named : le service est actif et les clés DNSSEC sont de confiance.">

*Redémarrage de named : le service est actif et les clés DNSSEC sont de confiance.*

Pour que la machine interroge son propre serveur, j'ai ajouté l'adresse du serveur dans `/etc/resolv.conf`, ainsi que le domaine de recherche, qui permet de taper `www` au lieu de `www.glsi.local` :

```
nameserver 192.168.1.14
options edns0 trust-ad
search glsi.local
```

<img src="images/dns_bind_08-resolv-conf.png" alt="Fichier /etc/resolv.conf : nameserver 192.168.1.14 et search glsi.local.">

*Fichier /etc/resolv.conf : nameserver 192.168.1.14 et search glsi.local.*

> Remarque : sur Ubuntu, `/etc/resolv.conf` est géré par `systemd-resolved` (l'en-tête du fichier dit « Do not edit »). La modification suffit pour le TP, mais elle peut être écrasée au prochain changement de réseau. Pour une configuration durable, il faut passer par Netplan ou par la configuration de `systemd-resolved`.

## 7. Tests de résolution

### 7.1 Premier test : erreur SERVFAIL

Le service tournait sans erreur apparente, mais le premier test avec `nslookup` a échoué :

```bash
nslookup
> set type=any
> glsi.local
```

<img src="images/dns_bind_09-nslookup-servfail.png" alt="Réponse SERVFAIL du serveur 192.168.1.14 pour glsi.local.">

*Réponse SERVFAIL du serveur 192.168.1.14 pour glsi.local.*

`SERVFAIL` signifie que le serveur a bien reçu la question mais n'a pas pu y répondre. Dans mon cas, les chemins déclarés dans `named.conf.local` (`/etc/bind/db.glsi` et `/etc/bind/db.192`) ne correspondaient pas à l'emplacement réel des fichiers, que j'avais rangés dans `/etc/bind/zones/` : la zone ne pouvait donc pas être chargée. Le service `named` démarre quand même dans ce cas, ce qui explique pourquoi `systemctl status` ne montrait aucun problème.

J'ai corrigé les chemins, puis redémarré le service :

```
zone "glsi.local" {
        type master;
        file "/etc/bind/zones/db.glsi";
};

zone "1.168.192.in-addr.arpa" {
        type master;
        file "/etc/bind/zones/db.inv";
};
```

### 7.2 Tests avec `nslookup`

Après la correction, le serveur répond :

<img src="images/dns_bind_10-nslookup-ok.png" alt="nslookup : enregistrements SOA, NS et MX de glsi.local.">

*nslookup : enregistrements SOA, NS et MX de glsi.local.*

- avec `set type=any`, on obtient l'enregistrement **MX** (`10 mail.glsi.local.`), le **SOA** (origine `ns1.glsi.local`, série `2026101501`, valeurs identiques au fichier de zone) et le **NS** (`ns1.glsi.local.`) ;
- avec `set type=A`, `glsi.local` renvoie « No answer ». Ce n'est pas une erreur : je n'ai défini aucun enregistrement `A` pour le nom de la zone lui-même, seulement pour `ns1`, `www`, `mail` et `client1` ;
- avec `set type=MX`, on retrouve bien `mail.glsi.local` avec la priorité 10.

### 7.3 Tests avec `dig`

```bash
dig www.glsi.local
dig MX glsi.local
```

<img src="images/dns_bind_11-dig-www-mx.png" alt="dig : résolution de www.glsi.local et de l'enregistrement MX.">

*dig : résolution de www.glsi.local et de l'enregistrement MX.*

- `www.glsi.local` est résolu en **192.168.1.5**, avec un TTL de 604800 s, valeur du `$TTL` du fichier de zone.
- Dans les drapeaux de la réponse, `aa` (authoritative answer) confirme que la réponse vient directement du serveur qui fait autorité sur la zone.
- La requête `MX` renvoie `10 mail.glsi.local.`, et BIND ajoute spontanément l'adresse de `mail` (192.168.1.14) dans la section `ADDITIONAL`.
- `dig` affiche un avertissement : le suffixe `.local` est réservé au DNS multicast (mDNS). Cela n'empêche pas le TP de fonctionner, mais en production il vaut mieux éviter ce suffixe.

Enfin, je vérifie que le serveur sait aussi résoudre un nom extérieur grâce aux redirecteurs :

```bash
dig google.com
```

<img src="images/dns_bind_12-dig-google.png" alt="dig google.com : réponse obtenue via les redirecteurs.">

*dig google.com : réponse obtenue via les redirecteurs.*

La réponse est correcte (`172.217.22.46`) mais, cette fois, le drapeau `aa` est absent : le serveur n'a pas autorité sur `google.com`, il a transmis la question à 8.8.8.8 ou 1.1.1.1 et renvoyé leur réponse. Le temps de requête (223 ms) est plus élevé que pour la zone locale (3 à 11 ms), puisqu'il faut interroger un serveur distant. Le serveur fonctionne donc bien à la fois comme serveur faisant autorité et comme serveur récursif.

## 8. Validation des fichiers de configuration

BIND fournit deux outils pour vérifier la syntaxe avant de redémarrer le service :

```bash
named-checkconf
named-checkzone 1.168.192.in-addr.arpa /etc/bind/zones/db.inv
sudo systemctl restart named
```

<img src="images/dns_bind_13-verification-zone-inverse.png" alt="named-checkconf sans erreur et named-checkzone : la zone inverse est chargée.">

*named-checkconf sans erreur et named-checkzone : la zone inverse est chargée.*

`named-checkconf` n'affiche rien : la configuration est correcte. `named-checkzone` confirme que la zone inverse est chargée avec le numéro de série `2026101501` et conclut par `OK`. Je n'ai relancé `named` qu'après ces deux contrôles. C'est la bonne habitude à prendre : la validation de la zone directe se fait de la même manière (`named-checkzone glsi.local /etc/bind/zones/db.glsi`). Elle m'aurait montré tout de suite que mes chemins du début étaient faux.

## 9. Difficultés rencontrées

| Problème | Cause | Solution |
|---|---|---|
| `Permission non accordée` en copiant `named.conf.options` | Les fichiers de `/etc/bind` appartiennent à `root` | Utiliser `sudo cp` |
| `network unreachable resolving './NS/IN'` dans le journal | Les serveurs racine sont d'abord essayés en IPv6, absent sur la VM | Sans gravité : le serveur résout normalement (test `dig google.com`) |
| `SERVFAIL` sur `glsi.local` alors que `named` est actif | Chemins des fichiers de zone faux dans `named.conf.local` | Pointer vers `/etc/bind/zones/db.glsi` et `/etc/bind/zones/db.inv`, puis redémarrer |
| « No answer » pour `glsi.local` en type A | Aucun enregistrement A défini pour le nom de la zone | Comportement normal ; interroger `www`, `mail`, `ns1`… |
| Avertissement « .local is reserved for Multicast DNS » | `.local` est réservé au mDNS | Acceptable en TP ; éviter ce suffixe en production |

## Conclusion

Le serveur BIND9 répond correctement : il fait autorité sur la zone `glsi.local` (enregistrements A, CNAME, MX et NS vérifiés avec `nslookup` et `dig`) et sert de résolveur pour les autres noms grâce aux redirecteurs 8.8.8.8 et 1.1.1.1. La zone inverse est écrite et validée avec `named-checkzone`.

Ce TP m'a surtout montré deux choses. D'abord, un `named` « actif » ne prouve pas que les zones sont chargées : c'est le test de résolution, ou `named-checkzone`, qui le prouve. Ensuite, le numéro de série du SOA doit être augmenté à chaque modification d'une zone, sinon les serveurs secondaires ne la rafraîchissent pas.

Pour relier ce TP au précédent, il restera à faire distribuer ce serveur DNS par Kea à la place de 1.1.1.1 et 8.8.8.8. Il faudra pour cela ajouter l'adresse 192.168.10.1 dans `listen-on` et le réseau 192.168.10.0/24 dans `allow-query` et `allow-recursion`, puis déclarer `domain-name-servers` dans la configuration DHCP.

---

# TP 7 : Partage de fichiers avec SMB/CIFS et Samba

## Introduction

Le partage de fichiers en réseau permet à plusieurs machines d'utiliser un même dossier, comme s'il était local. Sous Windows comme sous Linux, il repose sur le protocole **SMB** (aussi appelé CIFS), qui utilise le port TCP 445. Sous Linux, le service est assuré par **Samba**.

Dans ce TP, j'ai travaillé dans les deux sens :

- **Windows vers Linux** : partager un dossier depuis le poste Windows, avec des comptes et un groupe dédiés, puis y accéder depuis la VM Linux avec `smbclient` ;
- **Linux comme serveur** : installer Samba sur la VM Ubuntu, créer un partage `partagelinux` réservé à un utilisateur, puis le tester.

## 1. Environnement de travail

| Élément | Détail |
|---|---|
| Poste Windows | Hôte `DESKTOP-FQ4LAIS`, adresse 192.168.1.5, PowerShell 5.1 |
| VM Linux | Ubuntu (`lamined-VirtualBox`), adresse 192.168.1.14, Samba 4.23.6 |
| Réseau | 192.168.1.0/24, les deux machines sont sur le même réseau |
| Protocole | SMB sur le port TCP 445 |
| Comptes Windows | `etudiant1` et `etudiant2`, membres du groupe local `GLSI` |
| Dossier partagé Windows | `service_reseau` (sur le Bureau) |
| Compte Samba Linux | `sambauser` |
| Dossier partagé Linux | `/srv/samba/partagelinux`, partage `partagelinux` |

# Partie A : partager un dossier depuis Windows

## 2. Préparation du poste Windows

Toutes les commandes de cette partie sont lancées dans PowerShell, ouvert en administrateur.

### 2.1 Profil réseau

Je commence par regarder le profil de la connexion Wi-Fi :

```powershell
Get-NetConnectionProfile
```

<img src="images/smb_01-profil-public.png" alt="Profil réseau du Wi-Fi : catégorie Public.">

*Profil réseau du Wi-Fi : catégorie Public.*

Le réseau est classé **Public**. Dans ce profil, Windows applique les règles de pare-feu les plus strictes et le partage de fichiers n'est pas autorisé par défaut. Je passe donc l'interface (index 11) en profil **Privé** :

```powershell
Set-NetConnectionProfile -InterfaceIndex 11 -NetworkCategory Private
```

<img src="images/smb_02-profil-prive.png" alt="Passage de l'interface en profil réseau Privé.">

*Passage de l'interface en profil réseau Privé.*

### 2.2 Versions du protocole SMB

Je vérifie ensuite quelles versions de SMB sont actives :

```powershell
Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol, EnableSMB2Protocol
```

<img src="images/smb_03-smb1-desactive.png" alt="La fonctionnalité SMB1Protocol est désactivée (State : Disabled).">

*La fonctionnalité SMB1Protocol est désactivée (State : Disabled).*

SMB 1.0 est désactivé (`State : Disabled`). Dans la configuration du serveur, `EnableSMB1Protocol` vaut `False` et `EnableSMB2Protocol` vaut `True` (première commande de la capture suivante). C'est le comportement voulu : SMB 1 est un protocole ancien et vulnérable, utilisé en 2017 par le ver WannaCry, et il ne doit plus être employé.

### 2.3 Comptes utilisateurs et groupe

Je crée deux comptes locaux, `etudiant1` et `etudiant2` :

```powershell
New-LocalUser -Name "etudiant1" -Password (ConvertTo-SecureString "passer" -AsPlainText -Force)
New-LocalUser -Name "etudiant2" -Password (ConvertTo-SecureString "passer" -AsPlainText -Force)
```

<img src="images/smb_04-config-smb-utilisateurs.png" alt="SMB1 désactivé et SMB2 activé, puis création des comptes etudiant1 et etudiant2.">

*SMB1 désactivé et SMB2 activé, puis création des comptes etudiant1 et etudiant2.*

> Remarque : le mot de passe est écrit en clair dans la commande, ce qui est acceptable pour un TP. Dans un usage réel, il vaut mieux le saisir avec `Read-Host -AsSecureString` pour qu'il n'apparaisse pas dans l'historique.

Je crée ensuite le groupe `GLSI`, j'y ajoute les deux comptes, puis je vérifie ses membres :

```powershell
New-LocalGroup -Name "GLSI" -Description "groupe de partage de ressource GLSI"
Add-LocalGroupMember -Group "GLSI" -Member "etudiant1"
Add-LocalGroupMember -Group "GLSI" -Member "etudiant2"
Get-LocalGroupMember -Group "GLSI"
```

<img src="images/smb_05-groupe-glsi.png" alt="Création du groupe GLSI et vérification de ses deux membres.">

*Création du groupe GLSI et vérification de ses deux membres.*

Les deux comptes sont bien membres du groupe (`DESKTOP-FQ4LAIS\etudiant1` et `\etudiant2`, source `Local`). Gérer les droits au niveau d'un groupe évite de les redéfinir pour chaque utilisateur.

## 3. Création et partage du dossier

### 3.1 Le dossier

J'ai créé un dossier `service_reseau` sur le Bureau :

<img src="images/smb_06-dossier-service-reseau.png" alt="Dossier service_reseau sur le Bureau Windows.">

*Dossier service_reseau sur le Bureau Windows.*

### 3.2 Partage avancé et autorisations

Dans les propriétés du dossier, onglet **Partage**, puis **Partage avancé**, je coche « Partager ce dossier ». Le nom du partage est `service_reseau`, et le nombre d'utilisateurs simultanés est limité à 20.

<img src="images/smb_07-partage-avance.png" alt="Fenêtre de partage avancé : partage service_reseau, 20 utilisateurs maximum.">

*Fenêtre de partage avancé : partage service_reseau, 20 utilisateurs maximum.*

Le bouton **Autorisations** permet de choisir qui peut accéder au partage. J'ai ajouté le groupe `GLSI` et lui ai accordé le **contrôle total** (modifier et lecture comprises).

<img src="images/smb_08-autorisations-partage.png" alt="Autorisations du partage : le groupe GLSI a le contrôle total.">

*Autorisations du partage : le groupe GLSI a le contrôle total.*

> Remarque : l'entrée « Tout le monde » est ajoutée par défaut dans la liste. Pour que seul le groupe `GLSI` accède au dossier, il faut la supprimer.

### 3.3 Partage en PowerShell

On peut obtenir le même résultat en une commande avec `New-SmbShare`. J'ai créé un second partage, nommé `GLSI`, qui pointe vers le même dossier et donne le contrôle total à `etudiant1` :

```powershell
New-SmbShare -Name "GLSI" -Path "C:\Users\DELL\Desktop\service_reseau" -FullAccess "etudiant1"
```

<img src="images/smb_09-new-smbshare.png" alt="Création du partage GLSI avec New-SmbShare.">

*Création du partage GLSI avec New-SmbShare.*

Le même dossier est donc accessible sous deux noms de partage : `service_reseau` (créé en mode graphique, autorisations pour le groupe `GLSI`) et `GLSI` (créé en PowerShell, accès pour `etudiant1`). La suite du TP utilise `service_reseau`.

## 4. Accès depuis le client Linux

### 4.1 Installation des outils

Sur la VM Ubuntu, j'installe `smbclient` (client en ligne de commande, qui fonctionne comme un client FTP) et `cifs-utils` (qui permet de monter un partage dans l'arborescence du système) :

```bash
sudo apt install smbclient cifs-utils
```

<img src="images/smb_10-install-smbclient.png" alt="Installation de smbclient et cifs-utils.">

*Installation de smbclient et cifs-utils.*

### 4.2 Test du port 445

Avant de se connecter, je vérifie que le port SMB du poste Windows est joignable depuis la VM. L'option `-z` teste simplement la connexion sans envoyer de données, et `-v` affiche le résultat :

```bash
nc -zv 192.168.1.5 445
```

<img src="images/smb_11-test-port-445.png" alt="Le port 445 de 192.168.1.5 répond (succeeded).">

*Le port 445 de 192.168.1.5 répond (succeeded).*

La connexion réussit : le pare-feu Windows laisse passer SMB, ce qui confirme l'intérêt du passage en profil réseau Privé.

### 4.3 Connexion au partage

```bash
smbclient //192.168.1.5/service_reseau -U etudiant1
```

<img src="images/smb_12-smbclient-windows.png" alt="Connexion au partage service_reseau avec le compte etudiant1.">

*Connexion au partage service_reseau avec le compte etudiant1.*

Après saisie du mot de passe de `etudiant1`, l'invite `smb: \>` apparaît : la session est ouverte sur le partage du poste Windows. La mention `[WORKGROUP\etudiant1]` est le groupe de travail affiché par défaut par `smbclient`. L'authentification se fait bien avec le compte local créé sur le poste Windows.

# Partie B : serveur Samba sur Linux

## 5. Installation de Samba

```bash
apt install samba samba-common-bin -y
```

<img src="images/smb_13-install-samba.png" alt="Installation de samba et samba-common-bin.">

*Installation de samba et samba-common-bin.*

Le paquet `samba` fournit le serveur (`smbd`), et `samba-common-bin` les outils d'administration. Je vérifie la version installée :

```bash
smbd --version
```

<img src="images/smb_14-version-samba.png" alt="Version de Samba : 4.23.6.">

*Version de Samba : 4.23.6.*

## 6. Utilisateur et dossier partagé

Samba gère ses propres mots de passe, séparés de ceux du système, mais un utilisateur doit d'abord exister côté Linux. Je crée donc un compte dédié, sans dossier personnel (`-M`) et sans possibilité de connexion interactive (`-s /usr/sbin/nologin`). Il ne sert qu'à accéder au partage.

```bash
useradd -M -s /usr/sbin/nologin sambauser
mkdir -p /srv/samba/partagelinux
chown sambauser:sambauser /srv/samba/partagelinux
smbpasswd -a sambauser
```

<img src="images/smb_15-sambauser-dossier.png" alt="Création de sambauser, du dossier /srv/samba/partagelinux et du mot de passe Samba.">

*Création de sambauser, du dossier /srv/samba/partagelinux et du mot de passe Samba.*

`smbpasswd -a` ajoute l'utilisateur à la base de mots de passe de Samba et demande un mot de passe SMB (`Added user sambauser`).

## 7. Configuration du partage (`smb.conf`)

Je déclare le partage à la fin de `/etc/samba/smb.conf` :

```bash
sudo nano /etc/samba/smb.conf
```

<img src="images/smb_16-smb-conf-partage.png" alt="Bloc [partagelinux] ajouté dans smb.conf.">

*Bloc [partagelinux] ajouté dans smb.conf.*

Le bloc, dans sa forme correcte :

```
[partagelinux]
   comment = dossier partage par linux
   path = /srv/samba/partagelinux
   available = yes
   valid users = sambauser
   read only = no
   browseable = yes
   create mask = 0660
   directory mask = 2770
   writable = yes
```

| Directive | Rôle |
|---|---|
| `path` | Dossier du serveur mis à disposition |
| `valid users` | Seul `sambauser` peut accéder au partage |
| `read only = no` / `writable = yes` | Le partage est accessible en écriture (les deux directives sont équivalentes) |
| `browseable = yes` | Le partage apparaît dans la liste des ressources du serveur |
| `create mask = 0660` | Les nouveaux fichiers sont lisibles et modifiables par le propriétaire et le groupe |
| `directory mask = 2770` | Les nouveaux dossiers ont les mêmes droits, avec le bit `setgid` (le `2`) : ce qu'on y crée hérite du groupe du dossier |

### Vérification avec `testparm`

Avant de redémarrer Samba, je fais contrôler le fichier par `testparm` :

```bash
testparm
```

<img src="images/smb_17-testparm.png" alt="testparm : avertissement sur « valid user » et sur le nom NetBIOS.">

*testparm : avertissement sur « valid user » et sur le nom NetBIOS.*

La commande signale deux avertissements :

- `Unknown parameter encountered: "valid user"` : j'avais écrit `valid user` au lieu de `valid users`. Samba **ignore** une directive inconnue sans bloquer : le partage se charge, mais il n'est alors pas restreint à `sambauser`. Le bloc affiché plus haut contient la forme correcte. On le voit aussi dans le récapitulatif de `testparm` : le bloc `[partagelinux]` n'y contient aucune ligne `valid users`.
- `The 'netbios name' is too long (max. 15 chars)` : le nom de la machine (`lamined-VirtualBox`, 18 caractères) dépasse la limite des noms NetBIOS. Cela n'a pas de conséquence ici, NetBIOS étant désactivé (`disable netbios = Yes`).

Le récapitulatif confirme que le serveur est en mode `ROLE_STANDALONE` (serveur autonome, sans domaine) et que le partage est chargé avec `read only = No`, `create mask = 0660` et `directory mask = 02770`.

## 8. Démarrage du service

```bash
systemctl restart smbd
systemctl enable smbd
systemctl status smbd
```

<img src="images/smb_18-service-smbd.png" alt="Service smbd actif : « ready to serve connections ».">

*Service smbd actif : « ready to serve connections ».*

Le service est `active (running)` et activé au démarrage. Le journal indique `smbd: ready to serve connections...` : le serveur est prêt à accepter des connexions.

## 9. Test du partage

### 9.1 Test local depuis la VM

Je me connecte d'abord depuis la VM elle-même, avec le compte `sambauser` :

```bash
smbclient //localhost/partagelinux -U sambauser
```

<img src="images/smb_19-smbclient-local.png" alt="Connexion locale au partage partagelinux avec sambauser.">

*Connexion locale au partage partagelinux avec sambauser.*

Après saisie du mot de passe Samba, l'invite `smb: \>` s'affiche. Je teste ensuite l'écriture en créant un dossier, puis en listant le contenu :

```
smb: \> mkdir testwindows
smb: \> ls
```

<img src="images/smb_20-test-ecriture.png" alt="Création du dossier testwindows dans le partage.">

*Création du dossier testwindows dans le partage.*

Le dossier `testwindows` apparaît dans la liste, avec la date et l'heure de sa création : le partage est donc bien accessible en écriture pour `sambauser`.

### 9.2 Accès depuis Windows

Je teste ensuite le partage depuis le poste Windows. Dans l'Explorateur de fichiers, je saisis directement l'adresse du serveur Samba dans la barre d'adresse :

```
\\192.168.1.14
```

<img src="images/smb_21-explorateur-ip-serveur.png" alt="Explorateur Windows : accès à \\192.168.1.14.">

*Explorateur Windows : accès à \\192.168.1.14.*

Un bandeau jaune annonce que « le partage de fichiers est désactivé ». Il concerne la **découverte réseau** (l'affichage automatique des machines dans le dossier Réseau) et n'empêche pas de se connecter à une machine dont on connaît l'adresse.

Windows demande alors des identifiants. J'entre le compte Samba `sambauser` et son mot de passe :

<img src="images/smb_22-identifiants-sambauser.png" alt="Fenêtre Sécurité Windows : identifiants de sambauser pour 192.168.1.14.">

*Fenêtre Sécurité Windows : identifiants de sambauser pour 192.168.1.14.*

Le message en jaune précise que les stratégies de sécurité de Windows **bloquent l'accès invité non authentifié**. C'est le comportement attendu : le partage `partagelinux` n'est pas ouvert aux invités, il faut s'authentifier avec un compte connu de Samba.

Une fois les identifiants acceptés, le partage `partagelinux` apparaît dans l'Explorateur :

<img src="images/smb_23-partage-visible.png" alt="Le partage partagelinux est visible sur 192.168.1.14.">

*Le partage partagelinux est visible sur 192.168.1.14.*

En l'ouvrant, on retrouve le dossier `testwindows`, celui que j'avais créé depuis Linux avec `smbclient` : les données écrites côté Linux sont donc bien visibles côté Windows.

<img src="images/smb_24-testwindows-visible.png" alt="Contenu de partagelinux vu depuis Windows : le dossier testwindows.">

*Contenu de partagelinux vu depuis Windows : le dossier testwindows.*

Pour vérifier l'écriture dans l'autre sens, je crée cette fois un dossier depuis Windows, que je nomme `testlinux` :

<img src="images/smb_25-creation-testlinux.png" alt="Dossier testlinux créé depuis Windows dans le partage.">

*Dossier testlinux créé depuis Windows dans le partage.*

De retour dans la session `smbclient` sur la VM, je liste de nouveau le contenu du partage :

```
smb: \> ls
```

<img src="images/smb_26-ls-testlinux.png" alt="smbclient : testlinux (créé depuis Windows) apparaît à côté de testwindows.">

*smbclient : testlinux (créé depuis Windows) apparaît à côté de testwindows.*

Le dossier `testlinux` apparaît, avec l'heure de sa création (17:35:17), à côté de `testwindows` (17:30:24). Le partage fonctionne donc en lecture et en écriture dans les deux sens : ce qui est créé depuis Windows est visible côté Linux, et inversement.

## 10. Difficultés rencontrées

| Problème | Cause | Solution |
|---|---|---|
| Partage Windows inaccessible depuis le réseau | Profil réseau Wi-Fi en `Public` : règles de pare-feu strictes | `Set-NetConnectionProfile … -NetworkCategory Private` |
| `Unknown parameter "valid user"` dans `testparm` | Faute de frappe : la directive s'écrit `valid users` | Corriger la directive et relancer `testparm` |
| `The 'netbios name' is too long` | Nom de machine de 18 caractères, limite NetBIOS de 15 | Sans effet ici (NetBIOS désactivé) |
| Mot de passe visible dans la commande `New-LocalUser` | Mot de passe passé en clair avec `-AsPlainText` | Acceptable en TP ; utiliser `Read-Host -AsSecureString` ensuite |
| Entrée « Tout le monde » dans les autorisations du partage | Ajoutée par défaut par Windows | La supprimer pour ne laisser que le groupe `GLSI` |
| Bandeau « Le partage de fichiers est désactivé » dans l'Explorateur | La découverte réseau est désactivée sur le poste Windows | Sans effet pour l'accès direct : saisir `\\192.168.1.14` dans la barre d'adresse |
| Windows refuse l'accès invité au partage Samba | Les stratégies de sécurité bloquent l'accès non authentifié | S'authentifier avec le compte Samba `sambauser` |

## Conclusion

Les deux partages fonctionnent. Le dossier `service_reseau` du poste Windows est accessible depuis la VM Linux avec `smbclient` et le compte `etudiant1`. Le serveur Samba de la VM Ubuntu expose le partage `partagelinux`, accessible avec `sambauser` en local puis depuis l'Explorateur Windows (`\\192.168.1.14`). Un dossier créé d'un côté (`testwindows` depuis Linux, `testlinux` depuis Windows) est visible de l'autre : le partage fonctionne en lecture et en écriture, dans les deux sens.

Ce TP m'a montré que le partage de fichiers demande de régler plusieurs couches : le réseau (profil Privé et pare-feu sous Windows), l'authentification (comptes Windows, base de mots de passe propre à Samba), puis les droits sur le dossier (autorisations du partage, `create mask` et `directory mask` côté Linux). Il m'a aussi appris à vérifier la configuration avec `testparm` avant de redémarrer le service : c'est lui qui a révélé ma faute de frappe sur `valid users`, que Samba aurait sinon ignorée sans rien dire.
