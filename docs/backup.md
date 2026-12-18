# Резервные копии базы

Бесплатный Supabase копий не делает. Поэтому у нас два способа.

## Ночная копия в GitHub (основная)

`.github/workflows/backup.yml` каждую ночь в 02:30 снимает дамп, шифрует его
и хранит 30 дней в разделе Actions репозитория. Включается двумя секретами
(GitHub -> Settings -> Secrets and variables -> Actions):

- `SUPABASE_DB_PASSWORD` — пароль облачной базы (тот же, что в `.env.cloud`);
- `BACKUP_PASSPHRASE` — длинный пароль шифрования. Записать в надёжное место:
  без него копию не открыть.

Запустить вручную: Actions -> Backup -> Run workflow.

## Копия на этом Маке

```bash
tool/backup_db.sh
```

Кладёт `app.dump` и `auth.dump` в `~/OrdoBackups/<дата>`, хранит 14 последних.

## Восстановление

1. Скачать архив из Actions и расшифровать:
   `gpg -d ordo-YYYY-MM-DD.tar.gpg | tar -xf -`
2. Новый проект Supabase: применить миграции (`supabase db push`).
3. Сначала данные входа, потом данные магазина:

```bash
pg_restore -d "$URL" --no-owner --data-only auth.dump
pg_restore -d "$URL" --no-owner --clean --if-exists app.dump
```

Проверено 18.12.2026 на копии облака: вернулись 178 продаж, профили и
пользователи.
