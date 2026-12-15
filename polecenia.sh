#!/bin/bash
# Laboratorium 1 - Google Cloud - polecenia uzyte w cwiczeniu.
# Plik jest zapisem dokumentacyjnym, nie jest przeznaczony do uruchomienia jednym ciagiem.
# Wartosci w nawiasach kwadratowych nalezy zastapic wlasnymi.

##########################################
# 1. Cloud Shell - konfiguracja projektu
##########################################
gcloud config set project [ID_PROJEKTU]
gcloud config set compute/region europe-central2
gcloud config set compute/zone europe-central2-a
gcloud services enable compute.googleapis.com

##########################################
# 2. Siec VPC, podsiec i reguly zapory
##########################################
gcloud compute networks create vpc-zad1 --subnet-mode=custom

gcloud compute networks subnets create subnet-zad1 \
  --network=vpc-zad1 --region=europe-central2 --range=10.10.0.0/24

gcloud compute networks subnets list --network=vpc-zad1

# Port 22 tylko z mojego adresu IP
gcloud compute firewall-rules create fw-ssh-zad1 \
  --network=vpc-zad1 --direction=INGRESS --action=allow \
  --rules=tcp:22 --source-ranges=[MOJE_IP]/32 --target-tags=web

# Porty 80 i 443 dla wszystkich
gcloud compute firewall-rules create fw-http-zad1 \
  --network=vpc-zad1 --direction=INGRESS --action=allow \
  --rules=tcp:80,tcp:443 --source-ranges=0.0.0.0/0 --target-tags=web

##########################################
# 3. Klucz SSH (na komputerze lokalnym)
##########################################
ssh-keygen -t ed25519 -C "[uzytkownik]" -f ~/.ssh/gcp_zad1

##########################################
# 4. Maszyna wirtualna
# (w cwiczeniu utworzona w konsoli; ponizej rownowazne polecenie CLI)
# Plik z kluczem ma format: [uzytkownik]:ssh-ed25519 AAAA... [uzytkownik]
##########################################
gcloud compute instances create vm-zad1 \
  --zone=europe-central2-a --machine-type=e2-micro \
  --subnet=subnet-zad1 --tags=web \
  --image-family=debian-12 --image-project=debian-cloud \
  --boot-disk-size=10GB --boot-disk-type=pd-balanced \
  --metadata-from-file=ssh-keys=[PLIK_Z_KLUCZEM] \
  --labels=projekt=lab1,student=[nazwisko],zadanie=zad1

# Polaczenie z maszyna
ssh -i ~/.ssh/gcp_zad1 [uzytkownik]@[ZEWNETRZNE_IP]

##########################################
# 5. Oprogramowanie na maszynie (po zalogowaniu przez SSH)
##########################################
sudo apt update
sudo apt install -y apache2 php libapache2-mod-php php-mysql mariadb-server

sudo systemctl status apache2 --no-pager
sudo systemctl status mariadb --no-pager
php -v

# Baza danych: zawartosc pliku vm/baza.sql
sudo mariadb

# Zmienne srodowiskowe (wzor: vm/lab1env.conf.example)
sudo nano /etc/apache2/conf-available/lab1env.conf
sudo chmod 600 /etc/apache2/conf-available/lab1env.conf
sudo a2enconf lab1env
sudo systemctl reload apache2

# Strona (zawartosc pliku vm/index.php)
sudo rm /var/www/html/index.html
sudo nano /var/www/html/index.php

# Logi serwera
sudo tail -n 20 /var/log/apache2/error.log
sudo tail -n 10 /var/log/apache2/access.log

##########################################
# 6. Zarzadzanie i monitorowanie
##########################################
sudo reboot
uptime

# Zatrzymanie, zmiana rozmiaru, uruchomienie
gcloud compute instances stop vm-zad1 --zone=europe-central2-a
gcloud compute instances set-machine-type vm-zad1 \
  --zone=europe-central2-a --machine-type=e2-small
gcloud compute instances start vm-zad1 --zone=europe-central2-a

# Obciazenie procesora do testu metryk i alertu
sudo apt install -y stress
stress --cpu 2 --timeout 420

# Logi systemowe
sudo journalctl -n 20 --no-pager

# Snapshot dysku
gcloud compute disks snapshot vm-zad1 --zone=europe-central2-a \
  --snapshot-names=snap-vm-zad1-1 --storage-location=europe-central2

# Harmonogram wlaczania i wylaczania maszyny
gcloud compute resource-policies create instance-schedule sched-zad1 \
  --region=europe-central2 \
  --vm-start-schedule='0 8 * * 1-5' \
  --vm-stop-schedule='0 18 * * 1-5' \
  --timezone=Europe/Warsaw

gcloud compute instances add-resource-policies vm-zad1 \
  --zone=europe-central2-a --resource-policies=sched-zad1

##########################################
# 7. Wariant serverless (Cloud Run functions)
##########################################
gcloud services enable cloudfunctions.googleapis.com run.googleapis.com \
  cloudbuild.googleapis.com artifactregistry.googleapis.com

# W katalogu z plikami funkcja/main.py i funkcja/requirements.txt
gcloud functions deploy fn-zad1 \
  --gen2 --runtime=python312 --region=europe-central2 \
  --source=. --entry-point=strona \
  --trigger-http --allow-unauthenticated \
  --max-instances=2 --memory=256Mi

gcloud functions describe fn-zad1 --gen2 --region=europe-central2 \
  --format="value(serviceConfig.uri)"

##########################################
# 8. Metki (labels) funkcji
##########################################
gcloud run services update fn-zad1 --region=europe-central2 \
  --update-labels=projekt=lab1,student=[nazwisko],zadanie=zad1

##########################################
# 9. Usuniecie zasobow po zakonczeniu cwiczenia
##########################################
# Wariant A: wylaczenie calego projektu
# Konsola: IAM i administracja -> Ustawienia -> Wylacz (Shut down)
# gcloud projects delete [ID_PROJEKTU]

# Wariant B: usuniecie zasobow pojedynczo
gcloud functions delete fn-zad1 --gen2 --region=europe-central2
gcloud compute instances delete vm-zad1 --zone=europe-central2-a
gcloud compute snapshots delete snap-vm-zad1-1
gcloud compute resource-policies delete sched-zad1 --region=europe-central2
gcloud compute firewall-rules delete fw-ssh-zad1 fw-http-zad1
gcloud compute networks subnets delete subnet-zad1 --region=europe-central2
gcloud compute networks delete vpc-zad1

# Weryfikacja
gcloud compute instances list
gcloud functions list
gcloud compute snapshots list
