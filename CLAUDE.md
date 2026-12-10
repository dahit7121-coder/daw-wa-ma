# CLAUDE.md — ضوء وماء · Courant & Eau

## Contexte
Projet pour le **Supabase Builder Day Nouakchott** (90 min, solo). Les votes se font en ligne : chaque votant ouvre le lien Vercel **seul**. Il doit comprendre en 10 secondes et signaler en 5 secondes.

## Le projet
Carte en direct des coupures d'électricité et d'eau dans les 9 moughataas de Nouakchott. Deux boutons (⚡ / 💧) → choix du quartier → le signalement apparaît instantanément chez tous les visiteurs.

## État actuel
`index.html` est **déjà complet et fonctionnel**. Ne pas le réécrire : faire seulement les petites modifications demandées.

## Stack (ne pas changer)
- Un seul `index.html` (HTML + CSS + JS), `<script type="module">`, pas de framework, pas de build, pas de npm.
- Leaflet 1.9.4 (unpkg, `L` global). Fonds : CARTO Voyager (« 🗺️ Plan », par défaut) + Esri World Imagery (« 🛰️ Satellite »), contrôle de couches ; carte limitée aux bornes de Nouakchott (maxBounds, minZoom 11).
- `supabase-js` v2 en ESM : `https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm`
- Clé publishable/anon dans la page (protégée par RLS). **Jamais** de clé `service_role` / secrète.
- Page en `dir="rtl"`, la carte en `dir="ltr"`. Textes bilingues arabe · français. Police Tajawal (Google Fonts).

## Base de données (déjà créée, voir `supabase.sql`)
- `reports` : `id`, `type` ('electricite' | 'eau'), `quartier`, `lat`, `lng`, `bot`, `retabli`, `created_at`.
  - Contraintes : quartier dans la liste des 9, lat 17.90–18.25, lng −16.10 à −15.80.
  - RLS : SELECT pour tous ; INSERT sans le champ `bot`. Pas d'UPDATE/DELETE.
  - Realtime activé.
- `quartiers` : `nom`, `lat`, `lng` (centres), lecture seule.
- Cron `report-demo` : 1 signalement démo 🤖 toutes les 5 min ; supprime les signalements bot > 24 h.

## Fonctionnalités en place
- Carte : signalements des 24 dernières heures en repères ronds avec emoji (`L.divIcon`, classe `.pin`) : jaune ⚡ / bleu 💧 / vert ✅ ; plus pâle quand ancien ; onde animée sur les nouveaux ; badge 🤖 démo.
- En-tête : logo ⚡💧 en dégradé + compteurs ⚡/💧 des coupures sur 24 h (`#n-elec`, `#n-eau`, mis à jour dans `majCartes`).
- Bandeau d'aide en 3 étapes au-dessus de la carte (`#aide`, bilingue), fermable ; la fermeture est mémorisée (`localStorage` « aide-fermee »). Pas de page d'accueil séparée.
- Panneau des 9 moughataas : 🟢 0, 🟠 1–2, 🔴 ≥3 signalements sur 3 h ; triées par gravité ; clic = zoom.
- Signaler : mode « choisir l'endroit » — clic sur la carte (repère déplaçable) ou bouton 📍 GPS haute précision ; quartier le plus proche pré-sélectionné dans un <select> ; barre en bas (Annuler / Envoyer) ; points hors bornes refusés.
- Realtime (`postgres_changes` INSERT, canal `signalements`) : point animé + notification.
- Presence (canal `salle`) : « N en ligne ».
- Bouton « عادت ✅ · Rétabli » : signalement avec `retabli = true` (choix ⚡/💧 dans la barre). Les coupures avant le dernier rétabli ne comptent plus ; durée affichée (popup + notification) ; le bot 🤖 en envoie 1 sur 4.
- QR code « Scanne pour signaler » (coin bas, desktop seulement, clic = agrandir) : généré dans la page avec `qrcode@1.5.4` (jsDelivr +esm, import dynamique), encode l'URL de la page.

## Idées si du temps reste (une à la fois)
- Résumé IA via une Supabase Edge Function (clé IA côté serveur uniquement).

## Règles de travail
- Petits changements ciblés ; garder le style et la structure existants.
- Gérer les erreurs Supabase (toast + `console.error`).
- Tester avec Live Server ; après chaque étape qui marche, proposer commit + push.
