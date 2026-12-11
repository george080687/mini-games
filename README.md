# Мини-игры и переписка — статическая версия (v3)

SERVER_API_URL в index.html: https://easygames.moscow/WebForm4.aspx

## Обновление на GitHub Pages
Загрузите поверх старых только: index.html, README.md (остальные файлы
не менялись). Старый mini-games-site.zip из репозитория можно удалить.

## Как подключить Cloudflare (сервер остаётся на HTTP — на сервере ничего менять не нужно)
1. Зарегистрируйтесь на cloudflare.com (план Free), Add a site -> easygames.moscow -> Free.
2. Cloudflare покажет два NS-сервера. В личном кабинете NIC.RU замените
   NS-серверы домена на эти два (переход обычно за несколько часов).
3. В Cloudflare -> DNS добавьте записи:
   A  @    83.167.106.49   (Proxy — оранжевое облако)
   A  www  83.167.106.49   (Proxy)
4. Cloudflare -> SSL/TLS -> Encryption mode: Flexible (пока у сервера нет
   доверенного сертификата) или Full (когда выпустите через win-acme).
5. Готово: https://easygames.moscow открывает весь сайт с полной серверной
   частью, а ваш сервер продолжает работать по HTTP, как сейчас.

## CORS (нужен для запросов с GitHub Pages к easygames.moscow)
В web.config сайта на сервере, внутрь <system.webServer>:
<httpProtocol>
  <customHeaders>
    <add name="Access-Control-Allow-Origin" value="https://george080687.github.io" />
  </customHeaders>
</httpProtocol>
Если пользоваться сайтом только на easygames.moscow — CORS не нужен вовсе.

## Что работает в статической версии без сервера
Шахматы против ПК / за одним устройством, ловля мячей, спаси домов,
наследие, нарды против ПК.
Сетевые функции (чат, переписка, сетевые партии) заработают после шагов
Cloudflare и CORS выше.
