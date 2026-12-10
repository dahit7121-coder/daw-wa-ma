# ضوء وماء ⚡💧 Courant & Eau

**أين انقطعت الكهرباء والماء الآن في نواكشوط؟**
**Où sont les coupures d'électricité et d'eau en ce moment à Nouakchott ?**
*Live map of power and water outages in Nouakchott, Mauritania.*

🔗 **Démo : https://daw-wa-ma.vercel.app** ← (remplacer par ton lien Vercel)

Supabase Builder Day · Nouakchott 🇲🇷 · 10/12/2026

---

## المشكلة · Le problème
في نواكشوط تنقطع الكهرباء والماء كثيرًا، ولا يعرف أحد هل الانقطاع في بيته فقط أم في الحي كله، ولا منذ متى.
À Nouakchott, les coupures sont fréquentes, et personne ne sait si elles touchent seulement sa maison ou tout le quartier, ni depuis quand.

## الحل · La solution
خريطة حيّة: زرّ واحد للإبلاغ، وكل بلاغ يظهر فورًا عند جميع الزوار، مع حالة كل مقاطعة من المقاطعات التسع.
Une carte en direct : un bouton pour signaler, chaque signalement apparaît instantanément chez tous les visiteurs, avec l'état des 9 moughataas.

## Essayez en 10 secondes
1. Ouvrez le lien sur votre téléphone.
2. Appuyez sur **⚡ لا كهرباء** ou **💧 لا ماء** et choisissez votre quartier.
3. Votre point apparaît sur la carte, en direct, chez tout le monde.

## Supabase utilisé
| Fonction | Usage |
|---|---|
| **Database (Postgres)** | tables `reports` et `quartiers`, contraintes de validation |
| **Row Level Security** | tout le monde lit et signale ; personne ne modifie ni ne supprime |
| **Realtime – Postgres Changes** | chaque nouveau signalement apparaît instantanément + notification |
| **Realtime – Presence** | nombre de visiteurs en ligne en ce moment |
| **Cron** | signalements de démo 🤖 (clairement marqués) pour garder la carte vivante |

Schéma complet : [`supabase.sql`](supabase.sql)

## Stack
HTML / CSS / JavaScript · Leaflet + OpenStreetMap · supabase-js · Vercel · construit avec Claude Code.

## Et après ?
- QR codes dans les marchés, mosquées et boutiques de chaque quartier.
- Bouton « Rétabli ✅ » pour mesurer la durée des coupures.
- Résumé IA quotidien, données partagées avec la SOMELEC et la SNDE.

> Les points marqués 🤖 sont des données de démonstration.
