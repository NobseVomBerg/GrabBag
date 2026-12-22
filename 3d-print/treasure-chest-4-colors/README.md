# Schatzkiste (parametrisch, mehrfarbig)

Kleine Schatzkiste mit gewölbtem Deckel als OpenSCAD-Modell. Standardgröße 80 × 50 × 50 mm, alle Maße sind
Parameter. Gedacht für Mehrfarbdruck mit einem Filamentwechsler (z. B. Bambu Lab AMS), druckt aber auch einfarbig.

| ![Gedruckte Kiste](bilder/foto-geschlossen.jpg) | ![Modell geschlossen](bilder/geschlossen.png) |
|:---:|:---:|
| Gedruckt mit vier Farben PLA | Modell geschlossen |
| ![Modell offen](bilder/offen.png) | ![Druckplatte](bilder/druckplatte.png) |
| Modell offen | Druckplatte: Box und Deckel nebeneinander |

- **Nur gedruckte Teile:** keine Schrauben, kein Kleber. Als Scharnierstift dient ein Stück 1,75-mm-Filament.
- **Ohne Stützen:** Die Box steht aufrecht, der Deckel liegt mit der offenen Seite auf dem Druckbett.
- **Schnappverschluss:** Ein federnder Steg hinter der Vorderwand rastet in eine Nut im Deckel.
- **Deckel bleibt offen:** Ein Anschlag am Scharnier hält ihn bei etwa 110°.
- **Bis zu vier Farben:** Grundfarbe, Bänder mit Schloss, Motiv (Herz oder Stern), Akzente (Nieten, Schlüsselloch,
  inneres Motiv).

## Dateien

| Datei | Inhalt |
|---|---|
| [treasure-chest-4-colors.scad](treasure-chest-4-colors.scad) | Das Modell mit allen Parametern |
| [treasure-chest-4-colors.3mf](treasure-chest-4-colors.3mf) | Fertiges Bambu-Studio-Projekt in Standardgröße: Farben zugewiesen, Einstellungen gesetzt (Profil für Bambu Lab X2D, 0,4-mm-Düse) |
| [stl/](stl/) | Fertige Druckdateien in Standardgröße, eine STL je Farbe, Box und Deckel nebeneinander |

## Drucken

**Am schnellsten mit der 3MF:** in Bambu Studio öffnen, bei Bedarf den eigenen Drucker wählen, die vier PLA-Farben den
eigenen Filamenten zuordnen, slicen und drucken. Das PETG in der Filamentliste wird nicht gebraucht.

**Mit den STLs**, für andere Slicer oder eigene Maße (beschrieben für Bambu Studio, andere Slicer mit
Mehrteil-Objekten gehen entsprechend):

1. Alle vier Dateien aus `stl/` gleichzeitig ins Fenster ziehen und die Frage, ob sie als **ein Objekt mit
   mehreren Teilen** geladen werden sollen, mit Ja beantworten. Nur so bleiben die Teile passend zueinander.
2. In der Objektliste jedem Teil ein Filament zuweisen: `1-body` (Grundfarbe), `2-straps` (Bänder, Schloss),
   `3-motif` (Herz oder Stern), `4-accents` (Nieten, Schlüsselloch, inneres Motiv).
   Wer weniger Farben hat, gibt mehreren Teilen dasselbe Filament.
3. Ausrichtung nicht ändern. Stützen aus, 0,2 mm Schichthöhe, 2 Wände und 15 % Füllung reichen.
4. Für den Scharnierstift 45 mm Filament gerade abschneiden (oder eine Kupferader, siehe unten).

### Zeit und Filament sparen

Die Bänder laufen über die ganze Höhe, deshalb wechselt der Drucker in fast jeder Schicht die Farbe. Den größten Teil
der Zeit spült er nur die Düse. Werte aus Bambu Studio für die 3MF:

| Variante | Druckzeit | Filament |
|---|---|---|
| Wie in der 3MF: vier Farben über eine Düse | gut 9 h | 169 g, davon 47 g für die Kiste |
| Ohne eigene Akzentfarbe (`4-accents` bekommt das Filament der Bänder) | gut 7 h | 144 g |
| Drucker mit zwei Düsen: Schwarz auf die zweite Düse legen | gut 5,5 h | 96 g |

### Was man am Druck sieht

- **Schichtstufen auf der Wölbung:** 0,12 statt 0,2 mm Schichthöhe macht sie feiner, kostet aber deutlich mehr Zeit (mit
  zwei Düsen gut 9 statt 5,5 h). Variable Schichthöhe wirkt nur auf den gewählten Höhenbereich, dort aber auf Box und
  Deckel.
- **Raue Decke innen im Deckel:** Sie wird als Brücke frei in die Luft gedruckt (knapp 40 mm). Glatter werden sollte sie
  mit Stützen „nur auf Druckplatte" und PETG als Trennschicht (oberer Z-Abstand 0). Laut Slicer kostet das bis zu 10 g
  und 25 Minuten mehr; probegedruckt ist diese Variante nicht.
- **Feine Linie rund um den Deckel, etwa 12 mm über dem Rand:** Auf dieser Höhe beginnt innen die flache Decke. Beim
  Abkühlen zieht sie sich vermutlich etwas zusammen, und die Außenwand versetzt sich minimal. Ein kleiner Grat an der
  Ecke lässt sich mit einem Messer abnehmen.

Der Verschlusssteg in der Box ist ebenfalls eine Brücke (36 mm), er druckt ohne Stützen.

## Zusammenbau

Den Deckel so auf die Box setzen, dass die Scharnierteile ineinandergreifen, und das Filamentstück von der Seite
durchschieben. In den drei Ösen der Box sitzt der Stift stramm, in den beiden des Deckels dreht er frei.

Statt Filament passt auch eine massive Kupferader mit 2,5 mm² (rund 1,8 mm Durchmesser, z. B. ein Rest
Installationsleitung). Sie ist steifer, und es muss kein Filament aus dem Drucker genommen werden. Ader gerade ziehen,
abisolieren, bündig ablängen und die Enden entgraten.

- Stift rutscht heraus: Filamentenden mit dem Feuerzeug leicht anstauchen oder `pin_fit_tight` verkleinern.
- Stift geht nicht hinein: mit einem 2-mm-Bohrer von Hand nachreiben oder `pin_fit_tight` vergrößern.

## Anpassen

`treasure-chest-4-colors.scad` in [OpenSCAD](https://openscad.org/) öffnen (Fenster → Customizer). Eine aktuelle
Entwicklungsversion rendert das Modell in Sekunden, die Version 2021.01 braucht deutlich länger.

| Parameter | Bedeutung | Standard |
|---|---|---|
| `width`, `depth` | Außenmaße der Kiste | 80, 50 |
| `total_height` | Höhe der geschlossenen Kiste | 50 |
| `lid_height` | Anteil des Deckels an der Höhe, höchstens `depth / 2 + 3` | 21 |
| `wall`, `floor_t`, `corner_r` | Wand, Boden, Eckenradius | 2.4, 1.6, 3 |
| `motif`, `motif_size` | `heart`, `star` oder `none` auf dem Deckel | `heart`, 20 |
| `straps`, `strap_w`, `strap_inset` | Bänder, ihre Breite und ihr Abstand vom Rand | an, 6, 13 |
| `base_trim`, `lock`, `accents` | Sockelleiste, Schloss, Nieten und Schlüsselloch | an |
| `open_angle` | Öffnungswinkel bis zum Anschlag | 105 |
| `latch`, `latch_bite` | Schnappverschluss und wie tief er einrastet | an, 0.45 |
| `play`, `pin_fit_tight`, `pin_fit_free` | Spiel im Scharnier und in den Stiftbohrungen | 0.3, 0.25, 0.5 |
| `lid_flat_ceiling` | Flache Decke im Deckel; aus = Deckel innen gewölbt, braucht dann Stützen | an |
| `part`, `piece` | Was gezeigt oder exportiert wird | `plate`, `both` |

Für den Mehrfarbdruck `part` nacheinander auf `body`, `straps`, `motif` und `accents` stellen und jeweils als STL
exportieren. Auf der Kommandozeile:

```
openscad -o treasure-chest-1-body.stl -D "part=\"body\"" treasure-chest-4-colors.scad
```

Die Farbparameter (`body_color` …) wirken nur auf die Vorschau und auf den farbigen 3MF-Export, nicht auf STL.

Maße in Standardgröße: innen 75 × 45 mm, 27 mm bis zum Rand plus Deckelraum. Hinten steht das Scharnier 7 mm
über, vorn die Haspe 2,4 mm.

## Passung nachstellen

Scharnier und Verschluss sind auf 0,4-mm-Düse und PLA ausgelegt und im Modell auf Kollisionen über den ganzen
Öffnungsweg geprüft. Ein Druck mit den Standardwerten passt. Wie stramm sie am Ende sitzen, hängt von Drucker und
Filament ab:

- Verschluss hält zu fest oder zu locker: `latch_bite` in Schritten von 0,1 ändern. Ganz ohne: `latch = false`.
- Deckel klemmt am Scharnier: `play` auf 0,35 bis 0,4 erhöhen.
- Für einen Probedruck `piece` auf `box` oder `lid` stellen.

## Herkunft und Lizenz

[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.de), siehe [LICENSE](../LICENSE): Drucken,
ändern und weitergeben ist erlaubt, solange der Urheber genannt wird, die Nutzung nicht kommerziell ist und
Bearbeitungen unter derselben Lizenz stehen. Gewerbliche Nutzung, auch der Verkauf von Drucken, nur nach Absprache
([Issue](https://github.com/NobseVomBerg/GrabBag/issues) genügt als Anfrage). Die Fassung aus Release 2026.12.0
stand noch unter MIT.

Das Modell ist eigenständig in OpenSCAD konstruiert, mit KI-Unterstützung. Die Idee einer
parametrischen Schatzkiste mit Filament-Scharnier ist verbreitet, etwa bei
[kjoe auf MakerWorld](https://makerworld.com/de/models/1089950-parametric-treasure-chest-v1-1-v2-available)
(FreeCAD, CC BY-NC-SA); von dort sind weder Dateien noch Maße übernommen.
