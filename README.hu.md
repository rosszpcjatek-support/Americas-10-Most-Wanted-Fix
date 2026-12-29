# America's 10 Most Wanted Fix

A 2004-es **America's 10 Most Wanted** (más néven **Fugitive Hunter: War on Terror**) ezzel rendesen fut Windows 10 és 11 alatt, dgVoodoo nélkül.

[English description](README.md)

![Előtte és utána: az első tengerparti pálya](docs/before-after.jpg)

## Mit javít?

| Hiba | A javítással |
|---|---|
| 640x480-ban indul | Az asztal felbontása, vagy amit beírsz |
| Széles kijelzőn széthúzott kép | Helyes képarány, állítható látószög |
| Nincs FPS-korlát | 60 FPS vagy tetszőleges korlát (120-szal is kipróbálva) |
| Apró ablak ablakos módban | Nagy, éles, átméretezhető ablak |
| Videó közben bezárva a háttérben tovább fut | Tényleg bezárul |
| A legtöbb átvezető nem ugorható át | Esc-kel átugorható |
| A verekedés a számbillentyűzettel megy | Egér, Q, E és szóköz (választható) |

A menü és a játékbeli kijelző továbbra is a képernyőhöz nyúlik, ahogy az eredetiben.

## Képek

Mind a javítással készült, 2560x1600-ban, 120 FPS-sel.

| | |
|---|---|
| ![Beach](docs/beach.jpg) | ![Jungle](docs/jungle.jpg) |
| ![Hacienda](docs/hacienda.jpg) | ![Thunder Rock](docs/thunder-rock.jpg) |
| ![Paris](docs/paris.jpg) | ![Catacombs](docs/catacombs.jpg) |

## Mi kell hozzá?

- A telepített játék.
- **Másolásvédelem nélküli** `A10MW.exe`, 2 408 448 bájt. Az eredeti lemezen lévő exe SafeDisc-védelmet kapott, ezt a Windows 10 és 11 nem tudja futtatni, és javítani sem lehet. Ilyen fájl nincs a csomagban, és a beszerzésében sem segítünk.
- A [DXVK 3](https://github.com/doitsujin/dxvk) által támogatott videokártya. Friss illesztőprogrammal ez általában megvan.

A csomagban nincs semmi a játék fájljaiból. A telepítő a saját példányodat írja át.

## Telepítés

1. Töltsd le a zipet a **Releases** oldalról, és csomagold ki bárhová.
2. Indítsd el az `Install.cmd` fájlt. Ha nem találja a játékot, válaszd ki az `A10MW.exe` fájlt a játék `MAKE` mappájában.
3. Válaszolj a kérdésekre. Az Enter a felajánlott értéket fogadja el.

Ha más beállítást szeretnél, futtasd újra. Az `Uninstall.cmd` visszateszi az eredeti fájlokat. Ha a játék a `Program Files` mappában van, jobb gombbal, rendszergazdaként indítsd.

## Játék

A telepítő két ikont tehet az asztalra: teljes képernyő és ablak. Kézzel: az `A10MW.exe` teljes képernyőn, az `A10MW.exe w` ablakban indul.

| Verekedés | Gombok |
|---|---|
| Bal ütés | bal egérgomb, Q |
| Jobb ütés | jobb egérgomb, E |
| Rúgás | szóköz, középső egérgomb |
| Védekezés | bal vagy jobb Shift |
| Guggolás | C, bal Ctrl |
| Elhajolás | R |
| Súgó | F1, H |

A régi számbillentyűk is működnek az újak mellett, és a játékban minden átállítható (Control Options).

## Beállítás telepítő nélkül

A `MAKE` mappában lévő `dxvk.conf` egyszerű szövegfájl:

| Sor | Mit jelent |
|---|---|
| `d3d9.maxFrameRate = 60` | FPS-korlát, 0 = nincs |
| `d3d9.samplerAnisotropy = 16` | textúrák élessége, 0 és 16 között |
| `dxvk.hud = fps` | FPS-kijelző, elé tett `#` jellel kikapcsolva |

## Ha valami nem jó

- **„This A10MW.exe has already been changed”**: már egy másik javítás van benne. Előbb tedd vissza a módosítatlan exét.
- **Nem indul a játék**: frissítsd a videokártya illesztőprogramját, utána nézd meg az `A10MW_d3d9.log` fájlt a `MAKE` mappában.
- **Fekete marad a teljes képernyő**: olyan felbontást válassz, amelyet a Windows is felsorol a kijelzőnél.
- **Már használod a FOV Fix (.asi) fájlt**: a telepítő észreveszi, és a látószöget arra hagyja.

## Mi van kipróbálva?

Egy Windows 11-es gépen, 2560x1600-as kijelzővel: a menü, az átvezetők és több pálya eleje, ablakban és teljes képernyőn, 120 FPS-sel. Nincs kipróbálva: Windows 10, teljes végigjátszás, kontroller, az eredeti hálózati mód. Az új verekedőgombok a játék verekedős módjában működnek, de egész verekedésben még nem próbáltuk őket.

Ha hibát találsz, nyiss egy bejelentést az Issues oldalon, és írd le, melyik pályán voltál és mit csináltál. Magyarul is jöhet.

## Köszönet

- A [DXVK](https://github.com/doitsujin/dxvk) (Philip Rebohle és mások) fordítja le a régi Direct3D 8-as hívásokat Vulkanra. A két DLL-je változtatás nélkül van a csomagban, lásd [THIRD-PARTY.md](THIRD-PARTY.md).
- A többi rész [MIT licencű](LICENSE). A módosított helyek listája: [docs/PATCHES.md](docs/PATCHES.md).

Ez rajongói munka, a játék készítőihez és kiadóihoz nincs köze. Minden név a tulajdonosáé.


## Credits

- [DXVK](https://github.com/doitsujin/dxvk) by Philip Rebohle and contributors translates the old Direct3D 8 calls to Vulkan. Its two DLL files are included unchanged, see [THIRD-PARTY.md](THIRD-PARTY.md).
- The rest of this project is under the [MIT license](LICENSE).

This is a fan project. It is not connected to the makers or publishers of the game. All names belong to their owners.