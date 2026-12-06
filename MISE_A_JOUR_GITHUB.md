# Mettre KELASI v2.3 sur GitHub (remplacement complet)

## 1. Remplacer les fichiers
Le téléversement GitHub (« Add files via upload ») **ajoute ou remplace** des fichiers mais **ne supprime pas** les anciens.
Supprime donc d'abord ces anciens fichiers/dossiers du dépôt s'ils existent encore :

- `dist/`, `assets/` (à la racine), `icons/` (à la racine)
- `sw.js`, `workbox-9c191d2f.js`, `favicon.svg`, `logo.svg`, `manifest.webmanifest`, `_redirects` (à la racine)
- `public/sw.js`, `src/components.tmp`, `src/styles.expenses.tmp`

Puis téléverse **tout le contenu** du dossier `kelasi-v2.3.0` (y compris le dossier caché `.github` et `.gitignore`).
Astuce : dans le navigateur, glisse le contenu du dossier, pas le dossier lui-même.

## 2. Netlify
Netlify reconstruit automatiquement (`npm run build`, dossier `dist`). Le nouveau service worker
remplace l'ancien : à la prochaine ouverture, l'app se recharge seule et affiche « Mise à jour appliquée ».
Version visible dans Réglages : **2.3.0**.

## 3. Supabase
1. SQL Editor : exécuter `SUPABASE_V1.8_CORRECTIF.sql` (si ce n'est pas déjà fait).
2. **Maintien actif (évite la pause après 7 jours sans usage)** : exécuter `SUPABASE_KEEPALIVE.sql` une fois.
3. La tâche GitHub `.github/workflows/supabase-keepalive.yml` tourne alors **chaque jour** toute seule :
   elle écrit un horodatage via la fonction `keep_alive()`. Aucun secret n'est obligatoire
   (l'URL et la clé publique de l'app sont utilisées par défaut). Pour un autre projet Supabase,
   créer les secrets `SUPABASE_URL` et `SUPABASE_ANON_KEY` (Settings → Secrets and variables → Actions).
4. Tester : onglet **Actions** → « Supabase keep-alive » → **Run workflow** (coche verte attendue).
   Dans Supabase : `select * from public.keepalive;` montre l'heure du dernier passage.

Remarque : GitHub désactive les tâches planifiées d'un dépôt sans commit pendant 60 jours. La tâche se
réactive elle-même à chaque passage pour éviter cela ; si jamais elle était désactivée, cliquer
« Enable workflow » dans l'onglet Actions.
