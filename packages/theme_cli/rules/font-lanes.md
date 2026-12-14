# Font lanes per profile

Every font belongs to exactly one profile. A theme uses only its own profile's fonts, for clocks and for dates, gauge text and widget text. Sheets: font-sheets/<profile>.png (clock sample, then date sample). Machine list: font-sheets/assignment.json.

Lanes for piyush, risecraft, abhishek and rajat follow widget-lanes.md. suraj's lane is chosen from the font catalog (rules 3 to 5). subhangi and annapurna have no lane definition yet; their lists below are provisional (subhangi: elegant serif and script; annapurna: hand-drawn and festive) and should be confirmed.

| Profile | Clock fonts | Date and widget text fonts |
|---|---|---|
| piyush | PPRightGothic-CompactDark, PPRightGothic-CompactBlack, PPRightGothic-TallRegular, PPRightGothic-TightMedium, PPRightGothic-Medium, Tungsten, Oswald-ExtraLight, Oswald-Light, Oswald-Regular, Oswald-Medium, Oswald-SemiBold, Oswald-Bold, Barber, Region, 1797-MEDIUM, 1797-POSTER, Monainn, Swansea, SwanseaBold, GapSansBlack, Biscora | Gilroy-Regular, Gilroy-Medium, Gilroy-SemiBold, Gilroy-Bold, Gilroy-Light, Gilroy-Thin, Gilroy-UltraLight, Gilroy-ExtraBold, Gilroy-Heavy, Gilroy-Black, HelveticaNeue |
| risecraft | Happy-Dance, Modak, Rono, LilitaOne, MochiyPopOne, Planet-Joy, Rawkner, Aiyari, Qilkabold, Moontok, SuperFunky-lgmWw, Aloevera, Groillim, Holen, New_Heavy, New_York, PlayfairDisplay, Quagi | SF_Rounded, SF_Soft, SF_Semibold, SF_Rails, SF_Stencil, Qanelas Black, Qanelas Bold |
| abhishek | Memesique-Regular, Raina, Anton-Regular, Gord, Bounesva, standie, Atlanta, emilio, Steve Madden, FaseBulan-BW633, Zingende, Phanter, Daimon, Red_Christmas, Volgian Demo, Crusher, Degolan, Harmera, AlfaSlabOne-Regular, Shrikhand-Regular, Rye-Regular, YatraOne-Regular, BungeeInline-Regular, Chewy-Regular, DMSerifDisplay-Regular, Limelight-Regular | Onest-Thin, Onest-ExtraLight, Onest-Light, Onest-Regular, Onest-Medium, Onest-SemiBold, Onest-Bold, Onest-ExtraBold, Onest-Black |
| rajat | Orbitron, Azonix, ethnocentric, Fablab, THE-GLITCH, Insideman, ANDMOREY, AnkhSanctuary-nROx4, ardela edge x01, Cakra-Normal, Kulture Type, HealTheWebB, RubikGlitch, ELASTRO, ELASTRO-Italic, Bulzing, HypnoAgent-8MoZZ, HypnoAgent3D-Yz7My, HypnoAgentCondensed-MVnWB, HypnoAgentItalic-BWxaG, HypnoAgent3DItalic-rgj48, HypnoAgentCondensedItalic-K7zWZ, Wintermesh, WintermeshThin, WintermeshBold, WintermeshBlack | Poppins, TT Interphases Pro Trial Bold, TT Interphases Pro Trial Black, Goia-Bold, Avenir |
| suraj | Yeseva One, Bebas Neue, Oxanium, Dune Rise, Creato Display, Quicksand, Comfortaa | Krub-Light, Krub-Regular, Krub-Medium, Krub-Bold, Krub-Italic, Creato Display, Quicksand, Comfortaa |
| subhangi | Violin, Matcha-EaLge, Opacity, Daisy, Moyers, Kulderin, Mica Valo, SorheBold, SorheRegular, VELAZQUEZ, Cartesian, hidayatullah, EngraversGothic_0, Volklore-Regular, reich | Gilroy-LightItalic, Gilroy-RegularItalic, Gilroy-MediumItalic, Gilroy-SemiBoldItalic, Gilroy-ThinItalic, Gilroy-UltraLightItalic, berrysans |
| annapurna | CoffeeHealing-1GrKe, CoffeeHealingItalic-RpP6o, CrotahFreeVersionItalic-z8Ev3, Juniory 1, Juniory 2, Vendetta, Zerbeer, frankenwinie, Ijenan-qZGYl | BrutalType, Gilroy-BoldItalic, Gilroy-ExtraBoldItalic, Gilroy-HeavyItalic, Gilroy-BlackItalic |

Not used anywhere (render badly or lack digits): Bhatikue, Bloody, BronexBoldExpanded, Brule, Busby, ChubbyPiglets, Deer Snow Regular, DripOctober-vm0JA, EVIL, ForestoCreepy-rgjvL, LemonstyleSweet-Regular, Listmax-Regular, PowerDisplay, ROTHEFIGHT, RetroNew, SalosendoPersonalUse-Regular, Zebra

Rules
1. Never use a font from another profile, including for the small date line.
2. Inside a profile rotate: no clock font twice in a batch of ten.
3. Suraj's clock fonts come from the catalog THEMES/fonts/info/Font_Collection_Report.csv (preview: THEMES/fonts/info/Font_Preview_Contact_Sheet.png). Use only the clock fonts in the table above: quality score 8.5 or higher and an OFL licence (commercial use Yes).
4. Any other catalog font needs the designer's confirmation of its licence first. Moderniz is never used, because its licence bans modification.
5. Pick Suraj's clock font by the catalog's recommended style: Yeseva One for elegant, fashion, jewelry, blush or gold; Bebas Neue for bold photography, sports or urban; Oxanium for HUD, cyber or dark tech; Dune Rise for desert, space or sci-fi posters; Creato Display for pastel skies or soft abstract art; Quicksand for calm pastel nature; Comfortaa for clouds and light gradients. Preview the digits on the wallpaper before using them.