# Отчёт о сборке и публикации WalletApp

21 декабря 2026 года

## Сборка и публикация

WalletApp — терминальное приложение на Java 17 для учёта личных финансов. Первый этап сборки использует Maven и JDK 17. Команда `mvn -B -ntp verify` запускает проверки и собирает исполняемый JAR. На втором этапе Temurin JRE 17 запускает JAR командой `java -jar /app/app.jar` от пользователя с UID 10001. Из этапа сборки копируется только JAR. Maven, компилятор Java и исходники остаются на этапе сборки. [Dockerfile](../Dockerfile)

Maven-проверки и Docker-публикация настроены в одном workflow. Job `verify` получает исходники, запускает проверки и сохраняет JAR. При отправке коммита в `main` job `publish` стартует после успешной `verify` и входит в GHCR со встроенным `GITHUB_TOKEN` с правом `packages: write`. Один вызов `docker buildx build` собирает образ для `linux/amd64` и `linux/arm64`, задаёт тег через `--tag` и публикует образ через `--push`. Тег `sha-<полный SHA коммита>` связывает образ с версией исходников. [Workflow](../.github/workflows/ci-cd.yml)

## Результаты проверок

| Проверка | Результат |
| --- | --- |
| Сборка Java | Job `verify` собрала и сохранила исполняемый JAR. Все 35 проверок Maven прошли. [Журнал job verify](https://github.com/failfilin/walletApp/actions/runs/50767899997/job/156663069767) |
| Локальная сборка Docker | Образ `walletapp:local` собран в Linux-VM на Apple Silicon для `linux/arm64`. Проверено, что в runtime есть JRE 17, а Maven, `javac` и каталог исходников отсутствуют. |
| Публикация в GHCR | Job `publish` успешно завершилась после `verify` в том же запуске workflow. GHCR принял образ с тегом коммита для обеих архитектур. [Журнал job publish](https://github.com/failfilin/walletApp/actions/runs/50767899997/job/156663660857) |
| Скачивание и запуск | GitHub Actions скачал и запустил образ после публикации. В локальной Linux-VM независимо подтверждены скачивание с пустой конфигурацией Docker и запуск варианта `linux/arm64`. [Публичный пакет WalletApp](https://github.com/users/failfilin/packages/container/package/walletapp) |
| Сохранение кошелька | Для локального и опубликованного образов проверены регистрация, вход, запись дохода и перезапуск с тем же томом. В обоих сеансах приложение показало `Баланс — 100.00`. |

OCI-индекс опубликованного образа имеет digest `sha256:dc1963f3f3c7f3402f1dabcea656d69a25472a00022cd9e966de1a11c435666d`. [Коммит, из которого собран образ](https://github.com/failfilin/walletApp/commit/42b8e5c4a4786c47e9d53f5f1ff3f102073563e7)

## Как повторить запуск

```sh
IMAGE=ghcr.io/failfilin/walletapp:sha-42b8e5c4a4786c47e9d53f5f1ff3f102073563e7
docker pull "$IMAGE"
docker run --rm -it -v walletapp-data:/data "$IMAGE"
```

Для проверки зарегистрируйте нового пользователя командой `register demo` и войдите через `login demo`. После каждой из этих команд введите пароль отдельной строкой. Добавьте доход командой `income 100 Зарплата` и выполните `balance`. Приложение покажет `100.00`. Введите `exit`, запустите контейнер с тем же томом и снова выполните `login demo` и `balance`.
