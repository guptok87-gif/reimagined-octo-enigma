Krótko
Dodaje stronę/landing opisujący Copilot Plans — funkcje, proponowane plany (Free / Pro / Enterprise), scenariusze użycia, integracje i FAQ.

Co zmienia ten PR
- Dodaje plik features/copilot/plans.md z opisem Copilot Plans (landing + przegląd planów).
- Zawiera sekcje: najważniejsze cechy, jak to działa, proponowane plany, scenariusze użycia, integracje, bezpieczeństwo, FAQ, wezwanie do działania.

Dlaczego
Ta treść ułatwi użytkownikom zrozumienie zakresu Copilot Plans i przyspieszy decyzję o testach lub wdrożeniu. Propozycje planów to jedynie sugestia funkcjonalna — proszę o doprecyzowanie cen/limitów przed merge.

Prośba do reviewerów
- Sprawdźcie spójność językową i styl z resztą dokumentacji.
- Zweryfikujcie sekcję „Proponowane plany” — dodać ceny/limity lub zostawić jako propozycję?
- Upewnijcie się, że lokalizacja pliku (features/copilot/plans.md) pasuje do struktury projektu i systemu generowania dokumentacji (MDX/frontmatter).
- Jeżeli generator dokumentacji wymaga frontmatter (title, sidebar_position itp.), zasugerujcie format.

Instrukcja testowania/preview
- Sklonuj forka upstream, zbuduj lokalnie stronę dokumentacji (np. mintlify dev / yarn start) i sprawdź widok plans.md.
- Sprawdź linki i formatowanie w przeglądarce.

Pliki zmienione
- features/copilot/plans.md (nowy plik)

Dodatkowe uwagi
- Proponuję uzupełnić cennik przed mergem lub oznaczyć sekcję jako „propozycja”.
- Jeśli chcecie, mogę dodać frontmatter (title, description, sidebar) zgodnie z wymaganiami projektu.

---
Plik wygenerowany automatycznie — proszę o review treści i doprecyzowanie cennika przed mergem.
