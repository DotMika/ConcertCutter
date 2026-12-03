# Installateur Windows classique (essais)

Le workflow **Vérifier l’installateur Windows** construit un installateur
hors ligne pour Windows 10/11 x64 et vérifie l'installation, la réinstallation,
la présence du raccourci Démarrer et la désinstallation sur un runner Windows.
Il produit un artefact d'essai non signé, sans publier de release ni modifier la
distribution portable. Sur une machine de test, vérifier également le
lancement depuis Démarrer, l'analyse et l'export d'un WAV, l'ouverture de la page
des versions depuis les options et la mise à niveau depuis une version
antérieure. Tester avec un compte standard et, pour le futur installateur
signé, un téléchargement depuis le canal réel.

L'installateur copie le même `ConcertCutter.exe` que le portable, sans toucher
à ses octets. Il installe pour l'utilisateur courant, sans demander les droits
administrateur, sous `%LOCALAPPDATA%\Programs\ConcertCutter` par défaut. Il ajoute
un raccourci dans Démarrer et une entrée dans les applications installées. La
désinstallation ne supprime pas les projets, exports et réglages. Le programme
installé ne se remplace pas lui-même : le lien dans Options ouvre la liste
officielle des versions. Pour mettre à jour, fermer l’application et lancer un
nouvel installateur, si disponible. Le fonctionnement du portable ne change pas.

## Construire localement

Sur Windows x64, installer Python, Node.js et Inno Setup 6.3 ou ultérieur.
Depuis la racine du dépôt :

```powershell
python -m pip install -r requirements.txt pyinstaller
.\build_exe.bat
.\windows\build-installer.ps1
```

Le résultat, `dist\ConcertCutter-Setup.exe`, et son empreinte
`dist\SHA256SUMS-Setup.txt` sont distincts du portable et de `SHA256SUMS.txt`.
Exécuter `.\windows\test-installer.ps1` uniquement sur une machine de test
propre : il installe, réinstalle et désinstalle l’application.

## Signature et éventuelle publication

L’installateur d’essai ne porte pas de signature Authenticode. Une empreinte
SHA-256 vérifie les octets, pas l'identité de l'éditeur. Ne demander à personne
de contourner un avertissement Windows. Avant de publier un installateur, choisir
une identité de signature de code approuvée et horodatée. Signer le binaire
portable d’abord si les deux distributions doivent partager le même binaire,
configurer le [SignTool d’Inno Setup](https://jrsoftware.org/inno-setup/documentation/topic_setup_signtool.htm)
pour signer l’installateur et le désinstallateur, vérifier les signatures
(`signtool verify /pa`), puis recalculer les empreintes des fichiers finaux.
La signature atteste l’identité de l’éditeur, mais ne garantit pas la disparition
immédiate des avertissements de réputation SmartScreen.

Après essais et validation, la publication de l’installateur est une étape
distincte : ajouter `ConcertCutter-Setup.exe` et son empreinte à la release, sans
remplacer `ConcertCutter.exe` ni son lien stable. Ne pas mettre de certificat,
de clé ou de jeton dans le dépôt. La version d'essai GitHub Actions ne comporte
aucun secret ni droit d'écriture sur les releases.
