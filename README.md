# Laboratorium 1 - Google Cloud: IaaS i serverless

Ćwiczenie z przedmiotu **Usługi i Platformy Deweloperskie dla Aplikacji w Chmurze**.

- Autor: Andrii Perevertailo, nr albumu [106244]
- Uczelnia: WSB Merito Wrocław
- Platforma: Google Cloud Platform (okres próbny z kredytem)
- Region: europe-central2 (Warszawa)

## Cel

Porównanie dwóch modeli wdrożenia tej samej prostej strony WWW odczytującej dane z bazy:

1. **IaaS** - maszyna wirtualna Compute Engine (Debian 12, Apache, PHP, MariaDB),
2. **serverless** - funkcja Cloud Run functions (Python).

## Struktura repozytorium

- `vm/index.php` - strona PHP odczytująca dane z bazy MariaDB,
- `vm/baza.sql` - skrypt tworzący bazę, tabelę, użytkownika i dane testowe,
- `vm/lab1env.conf.example` - wzór pliku ze zmiennymi środowiskowymi Apache (bez prawdziwego hasła),
- `funkcja/main.py` - funkcja HTTP (wariant serverless),
- `funkcja/requirements.txt` - zależności funkcji,
- `polecenia.sh` - polecenia gcloud i systemowe użyte w ćwiczeniu.

## Architektura

- Sieć VPC `vpc-zad1` z podsiecią `subnet-zad1` (10.10.0.0/24).
- Reguły zapory: port 22 tylko z mojego adresu IP, porty 80 i 443 dla wszystkich.
- Maszyna `vm-zad1` z tagiem sieciowym `web`, dostęp przez SSH z kluczem (ed25519).
- Funkcja `fn-zad1` (Cloud Run functions, 2. generacja), limit 2 instancji.

## Bezpieczeństwo

Hasła i dane dostępowe nie są przechowywane w kodzie ani w repozytorium.
Strona `index.php` odczytuje dane dostępowe do bazy ze zmiennych środowiskowych
ustawionych w konfiguracji Apache (plik dostępny tylko dla użytkownika root).
W repozytorium znajduje się wyłącznie plik wzorcowy z wartością zastępczą.

## Sprawozdanie

Pełne sprawozdanie ze zrzutami ekranu zostało oddane osobno w formie dokumentu.
