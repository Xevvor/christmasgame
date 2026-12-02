# TECHIN Kalėdų vibe coding 2026

Source is the owner-provided transcription of the official competition Discord announcements. No private Discord records are reproduced here.

## Official schedule and rules

The competition runs December 1, 2026 through January 4, 2027 at 23:59. Updates uploaded after the deadline will not be evaluated. On December 1 the story was published in `kalėdų-istorija` and development began. From December 2 through 22 the announced schedule calls for a morning challenge in `grinčo-trukdžiai` and GitHub updates. That schedule implies 21 challenges. Only challenge 1 is known here. The deadline time zone was not specified in the supplied extracts.

Participants work individually, may use any AI tools, and must create an original Christmas game. Inspiration, experimentation and describing desired behavior to AI tools are encouraged. The registered public GitHub repository must contain the game code and a README explaining how to launch and play it. Organizers evaluate that repository directly. There is no separate submission. Upload changes regularly. A separate commit per challenge is an official recommendation. Missed challenges may be added before the deadline.

The December 1 clarification says to begin from the official story immediately and adapt each challenge to the story and the participant's game idea. Use content with redistribution rights, protect private information and credentials, avoid inappropriate content and follow organizer and moderator decisions.

| Evaluation | Weight | Judges look for |
| --- | ---: | --- |
| Grinčo trukdžių įgyvendinimas | 40% | Number completed on time, originality, preservation of previous work |
| Veikimas ir stabilumas | 25% | Play from start to finish, correct input response, absence of crashes and broken features |
| Kūrybiškumas ir žaidimo patirtis | 20% | Original development of the official story, clarity, comfort and festive audiovisual atmosphere |
| Dokumentacija ir darbo procesas | 15% | Launch and play instructions, consistent development history |

## Official story · Pavogta žvaigždė

On the night of December 23, the Kelrodė žvaigždė darkened above Kalėdų Senelis's workshop after guiding the reindeer toward homes across the world for centuries. The elves found long green claw prints blackening the snow the following morning. A map and note hung on the workshop door.

> „Jūsų žvaigždė sudaužyta į dvylika šukių. Paslėpiau jas ten, kur niekas nedrįs eiti. Jei iki Kūčių vidurnakčio surinksite visas šukes, galbūt Kalėdos įvyks. Jei ne, šiais metais pasaulis jų neturės.
>
> – G.“

Grinčas descended from his cave on Ledinis kalnas. The map points to frozen lakes, an enchanted spruce forest, collapsing ice bridges and Grinčas's cave. The note adds „Paklauskit Kalėdų Senelio, ką jis padarė prieš 50 metų.“ Kalėdų Senelis looks away in silence. Recover exactly twelve shards by Kūčių vidurnaktis to restore the reindeer's guide and save Christmas. Why Grinčas hates Christmas and the event fifty years ago remain mysteries.

## Project interpretation and audit

| Finding | Classification and disposition |
| --- | --- |
| Shattered Star differs from the official story title | Permissible branding. Retain the registered project name with the Lithuanian subtitle Sudužusi žvaigždė. |
| v0.0.5 has Elin, Mika, one area and two English conversations without the official quest | Missing narrative integration, rather than a contradictory story. Introduce the twelve-shard objective and deadline in Lithuanian dialogue. No shard was awarded in the baseline. |
| Historical prototype had no countdown | Permissible. The story places the disappearance on the night of December 23, discovery the next morning and the deadline at Kūčių vidurnaktis. Retain urgency without specifying a revised calendar or adding a real-time timer. |
| No playable final act or canonical destination circuit | Remaining evaluation gap. The first trail is an approach to the enchanted forest. Lakes, bridges, Ledinis kalnas and the cave remain canonical future areas. |
| Public v0.0.4 has a Lithuanian presentation commit while local working files reached v0.0.6 on a v0.0.4 branch | Technical version divergence. The local branch is now `development`. Version metadata is in `project.godot`. A prepared public branch does not count as a submission. |
| Existing README explains launch and play | Requirement met in the baseline. Update the public-facing text in Lithuanian for new controls and scope. |
| Godot MIT, OFL fonts, earlier CC0 sample and local chirp | Attribution is present. Audit material and history again before publication. |
| Development and submission are separate | Publication proceeds through the registered public repository after review. |

No evidence in the supplied official information requires identical game and story titles, a specific engine, a countdown or a single language. Lithuanian localization and Lithuanian-inspired geography are project choices. Registration details and additional future announcements have not been independently verified.
