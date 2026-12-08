---
name: inchide-sesiune
description: Închide obiectivul curent - commit, intrare completă în jurnalul din CLAUDE.md și semnal că se poate da /clear. Folosește la finalul fiecărei etape sau sub-obiectiv, sau când utilizatorul scrie /inchide-sesiune.
---

# Închiderea unei sesiuni de lucru

Scopul: următoarea sesiune, pornită după `/clear`, trebuie să poată continua doar din CLAUDE.md, fără să piardă nimic esențial. Urmează pașii în ordine.

## 1. Verificare

- Rulează `flutter analyze`. Dacă au apărut probleme noi față de începutul sesiunii, repară-le sau notează-le în jurnal ca deschise.
- Rulează testele atinse de schimbările din sesiune (nu toată suita, dacă nu e nevoie). Compară cu punctul de referință din jurnal: pică doar ce pica și înainte?
- Dacă rularea testelor a modificat fișiere fără legătură cu munca (sfârșituri de linie în README-uri, `pubspec.yaml`, `version.dart` etc.), anulează-le cu `git restore`.

## 2. Commit

- `git status` → verifică să nu intre în commit fișiere de build, chei API sau fișiere temporare.
- Un commit (sau câteva, dacă sunt pași logic separați) cu mesaj clar în engleză.
- Nu face push fără să întrebi.

## 3. Jurnal

Adaugă în secțiunea „Jurnal de progres” din CLAUDE.md **o singură intrare**, la final, cu data de azi. Scrie concis, dar complet:

- **Ce s-a făcut**: etapa și pasul, ce funcționează acum.
- **Fișiere-cheie** create sau modificate, cu rolul lor într-o frază.
- **Decizii tehnice** luate în sesiune (bibliotecă aleasă, format de date, de ce), dacă există.
- **Starea testelor**: ce trece, ce pică și dacă e regresie sau punct de referință vechi.
- **Probleme deschise** și lucruri de verificat pe tabletă.
- **Următorul pas concret**, cu care începe sesiunea următoare.

Dacă o etapă e complet gata (criteriul ei a fost confirmat pe tabletă de utilizator), bifează-i căsuța în „Etapele versiunii 1”. Nu bifa pe baza propriei presupuneri.

Dacă jurnalul a devenit lung (peste ~40 de intrări), comprimă intrările vechi ale etapelor terminate într-un rezumat de 2–3 rânduri pe etapă, păstrând deciziile și capcanele.

Include modificarea CLAUDE.md în commit.

## 4. Mesaj final către utilizator

Încheie cu un mesaj scurt, în română, de forma:

> Gata: [ce s-a făcut într-o frază]. Jurnalul e actualizat și totul e salvat în Git.
> De testat pe tabletă: [ce anume, dacă e cazul].
> Poți da `/clear`. Următoarea sesiune: [următorul pas].

Nu începe alt obiectiv după acest mesaj.
