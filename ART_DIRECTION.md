# Vizualinė kryptis

*Shattered Star* vizualinis pagrindas – animacinio kalėdinio pasakojimo pikselių grafika. Aplinką sieja tamsūs indigo kontūrai, levandų atspalvio sniego šešėliai ir prislopintas slyvų spalvos takas. Gintaro spalvos žibintai suteikia šiltą atsvarą šaltai miško paletei.

Veikėjus lengva atskirti pagal siluetą. Keliautojas dėvi plačią mėlyną kepurę ir koralinį šaliką, Elin – aukštą gobtuvą ir akinius, Mika – pasvirusią žalsvą kepurę, ochros spalvos striukę ir krepšį per petį.

| Išteklius | Specifikacija |
| --- | --- |
| Veikėjų lapai | 216×128 PNG. Keturios kryptys, po tris stovėjimo ir šešis ėjimo kadrus. Kadro dydis 24×32. |
| Reljefas | 256×64 PNG, 16×16 plytelės. Sniego ir žemės kampai, kraštai bei jų variantai. |
| Eglės | 216×44 PNG, šeši 36×44 kadrai. Laja juda, kamieno pagrindas lieka vietoje. |
| Atvaizdavimas | 384×216 vidinis vaizdas, artimiausio kaimyno filtravimas ir sveikasis mastelis. |

Ėjimo kadruose kaitaliojama atraminė koja. Stovint batai lieka vietoje, o kvėpavimą ir šaliko judesį perteikia vieno pikselio pokyčiai. Žibintų šviesa piešiama dviem nedideliais laiptuotais plotais, todėl išlieka aiški ir nereikalauja papildomo apšvietimo efekto.

## Išteklių paruošimas

[Šaltiniai ir užklausos](agent-tools/cartoon/GENERATION.md) dokumentuoja, kaip DI sukurti vaizdai buvo atrenkami, apkarpomi, pritaikomi bendrai paletei ir papildomi rankomis aprašytais animacijos kadrais. Paruošti PNG jau įtraukti į Godot projektą. Vaizdų generavimo įrankių žaidimui paleisti nereikia.

Jei reikia atkurti veikėjų vaizdus iš įtrauktų šaltinių, iš saugyklos šaknies paleiskite:

```powershell
./agent-tools/cartoon/prepare-cartoon.ps1 Characters
```

Scenarijui reikia `System.Drawing` palaikančios Windows aplinkos. Reljefo generavimo scenarijus `agent-tools/cartoon/bake-crossing.gd` perrašo scenos reljefo sluoksnį, todėl kasdieniam žaidimo paleidimui jis nenaudojamas.
