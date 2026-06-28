# Déploiement Netlify

Ce dossier est prêt pour Netlify.

## Paramètres Netlify

- Build command : `npm run build`
- Publish directory : `public`
- Functions directory : `netlify/functions`

Ces valeurs sont déjà définies dans `netlify.toml`.

## Variables conseillées dans Netlify

À ajouter dans **Site configuration > Environment variables** :

```txt
JWT_SECRET=mettre-un-secret-long-et-unique
ADMIN_EMAIL=admin@ldm.local
ADMIN_PASSWORD=changer-ce-mot-de-passe
ADMIN_LOGIN_PATH=ldmimportation
```

## Identifiants par défaut

Si aucune variable n'est ajoutée :

```txt
Email : admin@ldm.local
Mot de passe : admin123
```

## Limite importante

Netlify Functions n'offre pas de stockage fichier permanent. Les données JSON, les imports et les fichiers générés fonctionnent, mais restent temporaires sur l'environnement serverless. Pour une vraie production multi-utilisateurs, il faudra brancher une base externe ou un stockage externe.
