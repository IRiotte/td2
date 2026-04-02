# TP dev mobile


## Lancer l'application

Ouvrir 2 terminaux: un pour le serveur API, un pour le client web.

### Terminal 1 - lancer le serveur backend

```bash
cd api
flask run
```

### Terminal 2 - lancer le client frontend

```bash
cd frontend
npm run dev --web-port=8000
```

rajouter -d Chrome pour lancer sur Chromium, et changer le numéro du port pour faire réaparraître la demande du nom

## Configuration Supabase

Pour utiliser Supabase comme base de données, modifier les variables dans le fichier `main.dart`

## Création des tables dans Supabase

Dans l'éditeur SQL de Supabase, exécuter le code suivant pour créer les deux tables :

```sql
create table users (
  username text primary key
);
alter table users enable row level security;
create policy "Accès public" on users for select to anon using (true);
create policy "Insertion publique" on users for insert to anon with check (true);

create table tasks (
  id int8 primary key,
  title text,
  description text,
  tags text,
  nbhours int4,
  difficulty int4,
  owner text,
  shared_with text
);
alter table tasks disable row level security;
```

