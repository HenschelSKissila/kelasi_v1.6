# KELASI v2.3.2 — Maintien actif de Supabase renforcé

- `SUPABASE_KEEPALIVE.sql` (nouveau, à exécuter une fois) : table `keepalive` protégée et fonction `keep_alive()`
  qui écrit l'heure du dernier passage — une vraie activité en base, sans toucher aux données de l'app.
- `.github/workflows/supabase-keepalive.yml` :
  - passage **quotidien** (au lieu de deux fois par semaine) ;
  - écriture via `keep_alive()`, avec lecture de secours si la fonction n'est pas encore créée ;
  - fonctionne **sans secret** (URL et clé publique de l'app par défaut ; secrets toujours possibles) ;
  - clé `sb_publishable_…` envoyée uniquement dans l'en-tête `apikey` (elle était aussi envoyée en `Authorization: Bearer`,
    ce que Supabase réserve aux jetons JWT) ;
  - 4 tentatives espacées, message clair si le projet est déjà en pause ;
  - réactivation automatique de la tâche pour éviter la désactivation GitHub après 60 jours sans commit.

## Vérifications
- YAML validé ; script testé contre un serveur Supabase simulé (fonction présente, et fonction absente avec bascule sur la lecture).
- SQL testé sur PostgreSQL : exécutable deux fois de suite, 3 appels = 3 passages comptés.
- Non testé : l'exécution réelle sur GitHub et sur ton projet Supabase (pas d'accès depuis cette session).
