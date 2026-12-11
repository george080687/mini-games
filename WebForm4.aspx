<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="WebForm4.aspx.cs" Inherits="RW_txt.WebForm4" Culture="ru-RU" UICulture="ru-RU" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html lang="ru">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta charset="utf-8" />
    <title>Мини-игры и переписка</title>
    <link rel="manifest" href="manifest.webmanifest">
    <link rel="icon" type="image/png" href="favicon-32.png" sizes="32x32">
   <link rel="icon" type="image/png" href="favicon-16.png" sizes="16x16">
   <link rel="apple-touch-icon" href="apple-touch-icon.png">
   <meta name="theme-color" content="#5e35a8">
   <meta name="viewport" content="width=device-width, initial-scale=1" />
    <link rel="stylesheet" type="text/css" href="site.css" />
 <meta name="apple-mobile-web-app-title" content="Мини-игры">
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true" />

        <h1>Мини-игры и переписка</h1>

        <!-- ИГРОВОЕ МЕНЮ -->
        <div class="gpanel visible" id="gamesMenu">
            <span class="menu-close" id="menuClose" title="Скрыть меню">закрыть</span>
            <div class="menu-title">&#127918; Похоже, вы не заняты — поиграем?</div>
            <ul class="menu-items">
                <li>
                    <button type="button" data-game="chess">&#9822; Шахматы
                        <span class="game-desc">Против компьютера, за одним устройством или по сети — в меню режима</span>
                    </button>
                </li>
                <li>
                    <button type="button" data-game="catch">&#127923; Ловля мячей
                        <span class="game-desc">Соберите 10 кубков — на каждый кубок взлетает ракета</span>
                    </button>
                </li>
                <li>
                    <button type="button" data-game="defend">&#127968; Спаси дома
                        <span class="game-desc">Защитите 5 домов от спутников — 5 раундов, 4 сезона и победный салют</span>
                    </button>
                </li>
                <li>
                    <button type="button" data-game="heritage">&#128176; Наследие
                        <span class="game-desc">Экономическая стратегия: 3 млн по наследству, 10 лет, вклад, накопительный счёт и биржа</span>
                    </button>
                </li>
                <li>
                    <button type="button" data-game="nards">&#127946; Короткие нарды
                        <span class="game-desc">Партия по коду с перепиской — как в сетевых шахматах, и своя музыка</span>
                    </button>
                </li>
            </ul>
        </div>

        <!-- ИГРОВАЯ ЗОНА -->
        <div class="gpanel">
            <div class="panel-title">Игры</div>
            <div class="games-toolbar">
                <button type="button" id="btnOpenMenu">&#127918; Игры</button>
            </div>

            <div class="game-placeholder" id="gamePlaceholder">
                Выберите игру в меню. Меню само откроется, если страница останется без действий на 20 секунд.
            </div>

            <!-- Шахматы -->
            <div class="game-area" id="gameChess">
                <button type="button" class="btn-gdesc" data-desc="chess">&#128214; Описание игры</button>
                <div class="chess-toolbar">
                    <select id="selMode" title="Режим игры">
                        <option value="pc" selected="selected">Против компьютера</option>
                        <option value="hs">За одним устройством</option>
                        <option value="net">Через интернет (сеть)</option>
                    </select>
                    <button type="button" id="btnNewGame">Новая игра</button>
                    <button type="button" id="btnUndoMove">Отменить ход</button>
                    <button type="button" id="netMusicBtn">Музыка: выкл</button>
                    <select id="selDepth" title="Сила компьютера">
                        <option value="2">Компьютер: легко</option>
                        <option value="3" selected="selected">Компьютер: средне</option>
                        <option value="4">Компьютер: сильно</option>
                    </select>
                </div>
                <div class="chess-toolbar" id="netPanel" style="display:none">
                    <button type="button" id="btnNetCreate">Создать партию</button>
                    <input type="text" id="netCodeInput" maxlength="10" placeholder="код партии" />
                    <button type="button" id="btnNetJoin">Присоединиться</button>
                    <span id="netInfo"></span>
                </div>
                <div id="netChatBox" style="display:none;max-width:640px;margin:0 auto;">
                    <div style="font-weight:bold;margin:8px 0 4px;color:#46505c;">Переписка с соперником</div>
                    <div id="netChatLog" style="max-height:160px;overflow-y:auto;border:1px solid #d7dce2;background:#fff;padding:6px;font-size:13px;margin-bottom:6px;"></div>
                    <input type="text" id="netChatInput" maxlength="300" style="max-width:420px;" placeholder="Сообщение сопернику..." />
                    <button type="button" id="netChatSend">Отправить</button>
                    <div class="hint">Переписка видна только участникам этой партии. Кнопка «Музыка» над доской работает в любом режиме — тихий эмбиент, играет до выключения или конца партии.</div>
                </div>
                <table id="chessBoard"></table>
                <div id="chessStatus">Ход белых — ваш ход</div>
                <div class="chess-toolbar">
                    <span id="chessScoreLine"></span>
                    <button type="button" id="btnScoreReset">Сбросить счёт</button>
                </div>
            </div>

            <!-- Ловля мячей -->
            <div class="game-area" id="gameCatch">
                <button type="button" class="btn-gdesc" data-desc="catch">&#128214; Описание игры</button>
                <div class="game-wrapper">
                    <h1>Ловля мячей</h1>
                    <div style="text-align:center; margin-bottom:8px;">
                        <label style="font-size:14px; cursor:pointer; user-select:none;">
                            <input type="checkbox" id="musicOn" checked="checked" />
                            Музыка и звук
                        </label>
                    </div>
                    <div id="gameContainer">
                        <canvas id="catchCanvas" width="600" height="400"></canvas>
                        <div id="gameUI">
                            <div>Счёт: <span id="score">0</span></div>
                            <div>Кубки: <span id="cups">0</span>/10</div>
                        </div>
                        <div id="gameOverScreen">
                            <div>GAME OVER</div>
                            <div>Твой финальный счёт: <span id="finalScore"></span></div>
                            <button type="button" class="restartBtn">Играть снова</button>
                        </div>
                        <div id="winScreen">
                            <div>ПОБЕДА!</div>
                            <div>Ты собрал 10 кубков!</div>
                            <button type="button" class="restartBtn">Играть снова</button>
                        </div>
                    </div>
                    <div class="catch-mobile-panel" id="catchMobilePanel">
                        <button type="button" id="catchMvLeft" title="Влево">&#9664;</button>
                        <button type="button" id="catchMvRight" title="Вправо">&#9654;</button>
                    </div>
                </div>
            </div>

            <!-- Спаси дома -->
            <div class="game-area" id="gameDefend">
                <button type="button" class="btn-gdesc" data-desc="defend">&#128214; Описание игры</button>
                <div class="game-wrapper">
                    <h1>Спаси дома!</h1>
                    <div class="defend-toolbar">
                        <button type="button" id="defendStart">Начать игру</button>
                        <button type="button" id="defendBuilder">Строитель — 5 &#8381;</button>
                        <button type="button" id="defendSoldier">Военный — 10 &#8381;</button>
                        <button type="button" id="defendRepair">Ремонт дома — 20 &#8381;</button>
                    </div>
                    <div id="defendContainer">
                        <canvas id="defendCanvas" width="640" height="400"></canvas>
                    </div>
                    <div id="defendMobilePanel">
                        <button type="button" id="defMvLeft" title="Влево">&#9664;</button>
                        <button type="button" id="defMvRight" title="Вправо">&#9654;</button>
                        <button type="button" id="defMvFire" class="def-fire" title="Выстрел или ремонт">&#9679; Действие</button>
                        <button type="button" id="defMvChar" class="def-char" title="Сменить персонажа">&#8635; Персонаж</button>
                    </div>
                    <div class="hint">
                        Мышкой кликните по военному или строителю — он станет активным (жёлтый маркер над головой).
                        Стрелки &#8592; &#8594; — движение, пробел — выстрел (военный) или начало ремонта дома (строитель, подойдите к дому).
                        Кнопками выше наймите новых персонажей. Три бомбы разрушают дом вместе с жителями,
                        потеря всех домов — поражение. Пять раундов, смена времён года, за ремонт дома казна получает 10 &#8381;.<br/>На телефоне под полем появляются кнопки: движение, «Действие» и смена персонажа; по персонажу можно тапнуть прямо на поле.
                    </div>
                </div>
            </div>

                        <!-- Короткие нарды -->
            <div class="game-area" id="gameNards">
                <button type="button" class="btn-gdesc" data-desc="nards">&#128214; Описание игры</button>
                <div class="chess-toolbar">
                    <select id="nardMode" title="Режим игры">
                        <option value="pc" selected="selected">Против компьютера</option>
                        <option value="hs">За одним устройством</option>
                        <option value="net">Через интернет (сеть)</option>
                    </select>
                    <button type="button" id="nardNew">Новая игра</button>
                    <button type="button" id="nardPass" disabled="disabled">Пропустить ход</button>
                    <button type="button" id="nardMusicBtn">Музыка: выкл</button>
                    <span id="nardNetInfo"></span>
                </div>
                <div class="chess-toolbar" id="nardNetPanel" style="display:none">
                    <button type="button" id="nardNetCreate">Создать партию</button>
                    <input type="text" id="nardNetCode" maxlength="10" placeholder="код партии" />
                    <button type="button" id="nardNetJoin">Присоединиться</button>
                </div>
                <div id="nardChatBox" style="display:none;max-width:700px;margin:0 auto;">
                    <div style="font-weight:bold;margin:8px 0 4px;color:#46505c;">Переписка с соперником</div>
                    <div id="nardChatLog" style="max-height:160px;overflow-y:auto;border:1px solid #d7dce2;background:#fff;padding:6px;font-size:13px;margin-bottom:6px;"></div>
                    <input type="text" id="nardChatInput" maxlength="300" style="max-width:420px;" placeholder="Сообщение сопернику..." />
                    <button type="button" id="nardChatSend">Отправить</button>
                    <div class="hint">Переписка видна только участникам этой партии. У нардов свой мотив — тихий, играет до выключения.</div>
                </div>
                <div id="nbWrap">
                    <div id="nbFrame">
                        <div class="nb-field" id="nbFieldL"></div>
                        <div id="nbBar">
                            <div class="nb-bargroup" id="nbBarW"></div>
                            <div class="nb-bargroup" id="nbBarB"></div>
                        </div>
                        <div class="nb-field" id="nbFieldR"></div>
                        <div id="nbDice"></div>
                        <div id="nbTrays">
                            <div class="nb-tray" id="nbTrayB"><div class="nb-traycount" id="nbTrayBc">0/15</div></div>
                            <div class="nb-tray" id="nbTrayW"><div class="nb-traycount" id="nbTrayWc">0/15</div></div>
                        </div>
                    </div>
                </div>
                <div id="nardStatus">Белые начинают — кубики уже брошены</div>
            </div>

<!-- Наследие -->
            <div class="game-area" id="gameHeritage">
                <button type="button" class="btn-gdesc" data-desc="heritage">&#128214; Описание игры</button>
                <div id="herWrap">
                    <div class="her-stats">
                        <div class="her-stat">Общий счёт: <b id="herMoney">0</b> &#8381;</div>
                        <div class="her-stat">Вклад: <b id="herBank">0</b> &#8381;</div>
                        <div class="her-stat">Накопительный: <b id="herSav">0</b> &#8381;</div>
                        <div class="her-stat">Население: <b id="herPop">5</b></div>
                        <div class="her-stat">Год: <b id="herYear">1</b>/10</div>
                        <div class="her-stat">Время: <b id="herTime">0:00</b> / 100 мин</div>
                        <div class="her-stat">Инфляция: <b id="herInfl">6%</b></div>
                    </div>
                    <div class="her-season-line" id="herSeason">Весна</div>
                    <div class="her-cols">
                        <div class="her-left">
                            <canvas id="herCanvas" width="640" height="320"></canvas>
                            <div class="her-row">
                                <button type="button" id="herStart" style="background:#dff5df;border-color:#5a9a5a;font-weight:bold;color:Black;">Начать игру</button>
                                <button type="button" id="herPause">Пауза</button>
                                <label style="font-size:13px;"><input type="checkbox" id="herMusic" checked="checked" /> Музыка</label>
                                <button type="button" id="herSave">Сохранить и выйти</button>
                            </div>
                            <div id="herLog"></div>
                        </div>
                        <div class="her-right">
                            <div class="her-card">
                                <div class="panel-title">Обязательные расходы</div>
                                <div class="her-row">
                                    <button type="button" id="herBuyFood">Купить еду — <span id="herFoodPrice">10 000</span> &#8381;</button>
                                    <span class="hint">каждые 20 сек; цена растёт с инфляцией и в 2 раза после роста населения</span>
                                </div>
                                <div class="her-row">
                                    <button type="button" id="herPayUtil">Оплатить ЖКХ — <span id="herUtilPrice">10 000</span> &#8381;</button>
                                    <span class="hint">каждые 80 сек; цена растёт с инфляцией и в 2 раза после роста населения; неуплата — штраф <span id="herFine">100</span> &#8381;</span>
                                </div>
                                <div class="her-row">
                                    <button type="button" id="herPayRest">Оплатить отдых — <span id="herRestPrice">50 000</span> &#8381;</button>
                                    <span class="hint">каждые 10 мин; цена растёт с инфляцией и в 2 раза после роста населения</span>
                                </div>
                                <div class="her-row">
                                    <button type="button" id="herPayCloth">Купить одежду — <span id="herClothPrice">10 000</span> &#8381;</button>
                                    <span class="hint">каждые 2,5 мин; цена растёт с инфляцией и в 2 раза после роста населения</span>
                                </div>
                                <div class="her-row">
                                    <button type="button" id="herPayMed">Купить лекарства — <span id="herMedPrice">10 000</span> &#8381;</button>
                                    <span class="hint">каждые 5 мин; цена растёт с инфляцией и в 2 раза после роста населения</span>
                                </div>
                                <div class="her-row">
                                    <button type="button" id="herBuyHouse">Купить дом — <span id="herHousePrice">1 500 000</span> &#8381;</button>
                                    <span class="hint">куплено домов: <b id="herHouses">0</b>/2 — 1-й нужен к концу 1-го года, 2-й — с 51-й минуты</span>
                                </div>
                            </div>
                            <div class="her-card">
                                <div class="panel-title">Банковский вклад (снять можно только в конце года)</div>
                                <div class="her-row">Сумма: <input type="text" id="herBankAmt" value="100000" /> <button type="button" id="herBankPut">Положить</button></div>
                                <div class="her-row">Ставка = инфляция года. Проценты начисляются в конце каждого года.</div>
                            </div>
                            <div class="her-card">
                                <div class="panel-title">Накопительный счёт (можно пополнять и снимать всегда)</div>
                                <div class="her-row">Сумма: <input type="text" id="herSavAmt" value="50000" /> <button type="button" id="herSavPut">Положить</button> <button type="button" id="herSavTake">Снять</button></div>
                                <div class="her-row">Та же ставка, что у вклада. Проценты — в конце года.</div>
                            </div>
                            <div class="her-card">
                                <div class="panel-title">Биржа: купить акцию</div>
                                <div class="her-row">Электроэнергетика (100 &#8381;): <input type="text" id="herSh0" value="10" /> <button type="button" data-sec="0" class="herBuyS">Купить</button> <button type="button" data-sec="0" class="herSellS">Продать всё</button></div>
                                <div class="her-row">Строительство (200 &#8381;): <input type="text" id="herSh1" value="10" /> <button type="button" data-sec="1" class="herBuyS">Купить</button> <button type="button" data-sec="1" class="herSellS">Продать всё</button></div>
                                <div class="her-row">Ритейл (300 &#8381;): <input type="text" id="herSh2" value="10" /> <button type="button" data-sec="2" class="herBuyS">Купить</button> <button type="button" data-sec="2" class="herSellS">Продать всё</button></div>
                                <div class="her-row">Тейк-профит (авто-продажа по цене): эл. <input type="text" id="herTP0" value="" placeholder="—" />, строит. <input type="text" id="herTP1" value="" placeholder="—" />, ритейл <input type="text" id="herTP2" value="" placeholder="—" /></div>
                                <div class="her-row">Лимит — до 1000 акций на сектор. Направление цены смотрите по стрелке индикатора на графике.</div>
                            </div>
                        </div>
                    </div>
                    <div class="hint">
                        Игра: 100 минут = 10 лет (10 минут — год). Начало: 3 000 000 &#8381; наследства, 5 жителей; с 51-й минуты население 10.
                        Стратегии: часть денег — во вклад (под процент года), часть — на накопительный счёт (та же ставка, но снять можно в любой момент), часть — в акции трёх секторов, часть держать на общем счёте.
                        Побеждает тот, кто к 100-й минуте сохранил дом, население и заработал больше наследства. Прогресс сохраняется в куки браузера.
                    </div>
                </div>
            </div>
        </div>
        <!-- КНОПКА ЧАТА -->
        <div class="gpanel chat-entry">
            <button type="button" id="chatToggle" class="chat-toggle-btn">&#128172; Чат<span class="chat-badge" id="chatBadge" style="display:none;">0</span></button>
        </div>

        <div id="chatWrap" style="display:none;">
        <!-- ЧАТ -->
        <div class="gpanel" id="chatPanel">
            <div class="panel-title">Чат</div>
            <div id="chatBox" aria-live="polite"></div>
            <div class="chat-toolbar">
                <input type="text" id="chatName" maxlength="50" placeholder="Ваше имя" />
                <input type="text" id="chatMsg" maxlength="500" placeholder="Сообщение..." />
                <button type="button" id="chatPhotoBtn" title="Прикрепить фото">&#128247; Фото</button>
                <button type="button" id="chatSend">Отправить</button>
            </div>
            <input type="file" id="chatFileInput" accept="image/jpeg,image/png" style="display:none;" />
            <div id="chatPhPrev" style="display:none;">
                <img id="chatPhImg" alt="предпросмотр фото" />
                <button type="button" id="chatPhX" title="Убрать фото">&#10005; убрать фото</button>
            </div>
            <div id="chatPhHint" class="hint" style="display:none;"></div>
            <div class="chat-sound-row">
                <label><input type="checkbox" id="chatSound" checked="checked" /> Звук новых сообщений</label>
                <span id="chatSoundStatus"></span>
            </div>
            <div class="chat-pm-row" style="margin-top:8px;">
                <button type="button" id="pmBtn">💬 Личные сообщения</button>
            </div>
            <div class="hint">Сообщения хранятся на сервере и видны всем посетителям страницы. Обновление каждые 2,5 секунды.</div>
        </div>

        <!-- ЛИЧНЫЕ СООБЩЕНИЯ -->
        <div class="gpanel" id="pmPanel" style="display:none;">
            <div class="panel-title">Личные сообщения</div>
            <div id="pmLogin">
                <div class="pm-row">
                    <button type="button" id="pmCreate">Создать диалог</button>
                </div>
                <div class="pm-row">
                    <input type="text" id="pmCodeInput" maxlength="6" placeholder="ключ диалога" />
                    <button type="button" id="pmJoin">Присоединиться</button>
                </div>
                <div id="pmInfo"></div>
                <div class="hint">Создайте диалог и передайте ключ собеседнику — он введёт его и присоединится. В диалоге могут общаться только двое. При выходе из режима переписка удаляется.</div>
            </div>
            <div id="pmChat" style="display:none;">
                <div id="pmInfoChat"></div>
                <div id="pmBox"></div>
                <div class="chat-toolbar">
                    <input type="text" id="pmMsg" maxlength="500" placeholder="Личное сообщение..." />
                    <button type="button" id="pmSend">Отправить</button>
                    <button type="button" id="pmLeave">Покинуть</button>
                </div>
            </div>
        </div>

        </div>

    </form>

    <script type="text/javascript">
        (function () {
            "use strict";

            /* ---------- МЕНЮ ИГР + ТАЙМЕР БЕЗДЕЙСТВИЯ ---------- */
            var IDLE_MS = 20000;
            var menu = document.getElementById("gamesMenu");
            var idleTimer = null;
            var menuDismissedByUser = false;

            function showMenu() { menu.classList.add("visible"); menuDismissedByUser = false; }
            function hideMenu() { menu.classList.remove("visible"); menuDismissedByUser = true; resetIdle(); }
            function resetIdle() {
                if (idleTimer) clearTimeout(idleTimer);
                if (menuDismissedByUser) return;
                if (menu.classList.contains("visible")) return;
                idleTimer = setTimeout(showMenu, IDLE_MS);
            }
            ["mousemove", "mousedown", "keydown", "wheel", "touchstart", "scroll"].forEach(function (ev) {
                window.addEventListener(ev, resetIdle, { passive: true });
            });
            document.getElementById("btnOpenMenu").onclick = function () { showMenu(); };
            document.getElementById("menuClose").onclick = function () { hideMenu(); };
            function selectGame(id) {
                if (window.__selectGame) window.__selectGame(id);
            }
            document.querySelectorAll("#gamesMenu .menu-items button").forEach(function (btn) {
                btn.onclick = function () {
                    selectGame(btn.getAttribute("data-game"));
                    menu.classList.remove("visible");
                };
            });

            resetIdle();
        })();
    </script>

    <script type="text/javascript">
    (function () {
        "use strict";
        /* ==================================================
           ШАХМАТЫ
           ================================================== */
        var AI_DEPTH = 3;

        var ChessSnd = (function () {
            var actx = null;
            function getCtx() {
                if (!actx) {
                    var AC = window.AudioContext || window.webkitAudioContext;
                    if (!AC) return null;
                    actx = new AC();
                }
                if (actx.state === "suspended") actx.resume();
                return actx;
            }
            function thock(freq, dur, vol) {
                var ctx = getCtx(); if (!ctx) return;
                var t = ctx.currentTime;
                var osc = ctx.createOscillator(), gain = ctx.createGain();
                osc.type = "triangle";
                osc.frequency.setValueAtTime(freq, t);
                osc.frequency.exponentialRampToValueAtTime(freq * 0.4, t + dur);
                gain.gain.setValueAtTime(vol, t);
                gain.gain.exponentialRampToValueAtTime(0.001, t + dur);
                osc.connect(gain); gain.connect(ctx.destination);
                osc.start(t); osc.stop(t + dur);
                var n = ctx.createBufferSource();
                var buf = ctx.createBuffer(1, Math.max(1, Math.floor(ctx.sampleRate * 0.03)), ctx.sampleRate);
                var d = buf.getChannelData(0);
                for (var i = 0; i < d.length; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / d.length);
                n.buffer = buf;
                var ng = ctx.createGain();
                ng.gain.setValueAtTime(vol * 0.6, t);
                ng.gain.exponentialRampToValueAtTime(0.001, t + 0.03);
                n.connect(ng); ng.connect(ctx.destination); n.start(t);
            }
            function beep(freq, dur, vol, type) {
                var ctx = getCtx(); if (!ctx) return;
                var t = ctx.currentTime;
                var osc = ctx.createOscillator(), gain = ctx.createGain();
                osc.type = type || "sine";
                osc.frequency.setValueAtTime(freq, t);
                gain.gain.setValueAtTime(vol, t);
                gain.gain.exponentialRampToValueAtTime(0.001, t + dur);
                osc.connect(gain); gain.connect(ctx.destination);
                osc.start(t); osc.stop(t + dur);
            }
            return {
                unlock:  function () { getCtx(); },
                select:  function () { thock(600, 0.05, 0.15); },
                move:    function () { thock(340, 0.09, 0.35); },
                capture: function () { thock(190, 0.16, 0.5); thock(280, 0.10, 0.3); },
                check:   function () { beep(880, 0.12, 0.25, "square"); },
                mate:    function () { beep(440, 0.20, 0.30, "square"); setTimeout(function () { beep(330, 0.30, 0.30, "square"); }, 180); },
                draw:    function () { beep(392, 0.25, 0.25, "sine"); }
            };
        })();

        var VAL = { p: 100, n: 320, b: 330, r: 500, q: 900, k: 0 };
        var KN = [[-2,-1],[-2,1],[-1,-2],[-1,2],[1,-2],[1,2],[2,-1],[2,1]];
        var DIAG = [[-1,-1],[-1,1],[1,-1],[1,1]];
        var ORTH = [[-1,0],[1,0],[0,-1],[0,1]];
        var ALL8 = DIAG.concat(ORTH);
        var GLYPH = { k: "\u265A", q: "\u265B", r: "\u265C", b: "\u265D", n: "\u265E", p: "\u265F" };
        var CENTER = [0,1,2,3,3,2,1,0, 1,3,5,6,6,5,3,1, 2,5,8,9,9,8,5,2,
            3,6,9,11,11,9,6,3, 3,6,9,11,11,9,6,3, 3,6,9,11,11,9,6,3,
            2,5,8,9,9,8,5,2, 1,3,5,6,6,5,3,1, 0,1,2,3,3,2,1,0];

        var chessHist, chessSel, chessLastMove, chessBusy, chessOver, chessGen = 0;
        var chessMode = "pc";
        var chessScored = false;
        var netCode = null, netRole = null, netTimer = null, netLastCount = -1;
        var boardEl = document.getElementById("chessBoard");
        var statusEl = document.getElementById("chessStatus");
        var netInfoEl = document.getElementById("netInfo");

        function sq(r, c) { return r * 8 + c; }
        function inB(r, c) { return r >= 0 && r < 8 && c >= 0 && c < 8; }
        function colorOf(p) { return p === p.toUpperCase() ? "w" : "b"; }

        function startState() {
            var b = new Array(64);
            var back = "rnbqkbnr";
            for (var c = 0; c < 8; c++) {
                b[c] = back[c]; b[8 + c] = "p";
                b[48 + c] = "P"; b[56 + c] = back[c].toUpperCase();
            }
            return { b: b, turn: "w", castle: { K: true, Q: true, k: true, q: true }, ep: -1 };
        }
        function clone(s) {
            return { b: s.b.slice(),
                     castle: { K: s.castle.K, Q: s.castle.Q, k: s.castle.k, q: s.castle.q },
                     turn: s.turn, ep: s.ep };
        }
        function attacked(b, t, byColor) {
            var tr = Math.floor(t / 8), tc = t % 8, i, r, c, p;
            var pr = byColor === "w" ? tr + 1 : tr - 1;
            for (i = -1; i <= 1; i += 2) {
                c = tc + i;
                if (inB(pr, c)) {
                    p = b[sq(pr, c)];
                    if (p && colorOf(p) === byColor && p.toLowerCase() === "p") return true;
                }
            }
            for (i = 0; i < 8; i++) {
                r = tr + KN[i][0]; c = tc + KN[i][1];
                if (inB(r, c)) {
                    p = b[sq(r, c)];
                    if (p && colorOf(p) === byColor && p.toLowerCase() === "n") return true;
                }
            }
            for (i = 0; i < 8; i++) {
                r = tr + ALL8[i][0]; c = tc + ALL8[i][1];
                if (inB(r, c)) {
                    p = b[sq(r, c)];
                    if (p && colorOf(p) === byColor && p.toLowerCase() === "k") return true;
                }
            }
            var rays = [[DIAG, "b"], [DIAG, "q"], [ORTH, "r"], [ORTH, "q"]];
            for (i = 0; i < 4; i++)
                for (var d = 0; d < rays[i][0].length; d++) {
                    r = tr + rays[i][0][d][0]; c = tc + rays[i][0][d][1];
                    while (inB(r, c)) {
                        p = b[sq(r, c)];
                        if (p) {
                            if (colorOf(p) === byColor && p.toLowerCase() === rays[i][1]) return true;
                            break;
                        }
                        r += rays[i][0][d][0]; c += rays[i][0][d][1];
                    }
                }
            return false;
        }
        function kingPos(b, white) {
            var k = white ? "K" : "k";
            for (var i = 0; i < 64; i++) if (b[i] === k) return i;
            return -1;
        }
        function inCheck(s) {
            var white = s.turn === "w";
            return attacked(s.b, kingPos(s.b, white), white ? "b" : "w");
        }
        function pseudoMoves(s) {
            var moves = [], b = s.b, white = s.turn === "w";
            for (var from = 0; from < 64; from++) {
                var p = b[from];
                if (!p || colorOf(p) !== s.turn) continue;
                var pt = p.toLowerCase(), r = Math.floor(from / 8), c = from % 8;
                var i, r1, c1, t, q;
                if (pt === "p") {
                    var dir = white ? -1 : 1, startRow = white ? 6 : 1, promoRow = white ? 0 : 7;
                    r1 = r + dir;
                    if (inB(r1, c) && !b[sq(r1, c)]) {
                        moves.push({ from: from, to: sq(r1, c), promo: r1 === promoRow });
                        if (r === startRow && !b[sq(r + 2 * dir, c)])
                            moves.push({ from: from, to: sq(r + 2 * dir, c), dbl: true });
                    }
                    for (i = -1; i <= 1; i += 2) {
                        c1 = c + i;
                        if (!inB(r1, c1)) continue;
                        t = sq(r1, c1); q = b[t];
                        if (q && colorOf(q) !== s.turn)
                            moves.push({ from: from, to: t, promo: r1 === promoRow });
                        else if (!q && t === s.ep)
                            moves.push({ from: from, to: t, ep: true });
                    }
                } else if (pt === "n" || pt === "k") {
                    var offs = pt === "n" ? KN : ALL8;
                    for (i = 0; i < offs.length; i++) {
                        r1 = r + offs[i][0]; c1 = c + offs[i][1];
                        if (!inB(r1, c1)) continue;
                        t = sq(r1, c1); q = b[t];
                        if (!q || colorOf(q) !== s.turn) moves.push({ from: from, to: t });
                    }
                    if (pt === "k") {
                        if (white) {
                            if (s.castle.K && !b[61] && !b[62] && b[63] === "R" &&
                                !attacked(b,60,"b") && !attacked(b,61,"b") && !attacked(b,62,"b"))
                                moves.push({ from: 60, to: 62, castle: "K" });
                            if (s.castle.Q && !b[59] && !b[58] && !b[57] && b[56] === "R" &&
                                !attacked(b,60,"b") && !attacked(b,59,"b") && !attacked(b,58,"b"))
                                moves.push({ from: 60, to: 58, castle: "Q" });
                        } else {
                            if (s.castle.k && !b[5] && !b[6] && b[7] === "r" &&
                                !attacked(b,4,"w") && !attacked(b,5,"w") && !attacked(b,6,"w"))
                                moves.push({ from: 4, to: 6, castle: "k" });
                            if (s.castle.q && !b[3] && !b[2] && !b[1] && b[0] === "r" &&
                                !attacked(b,4,"w") && !attacked(b,3,"w") && !attacked(b,2,"w"))
                                moves.push({ from: 4, to: 2, castle: "q" });
                        }
                    }
                } else {
                    var dirs = pt === "b" ? DIAG : pt === "r" ? ORTH : ALL8;
                    for (i = 0; i < dirs.length; i++) {
                        r1 = r + dirs[i][0]; c1 = c + dirs[i][1];
                        while (inB(r1, c1)) {
                            t = sq(r1, c1); q = b[t];
                            if (!q) moves.push({ from: from, to: t });
                            else {
                                if (colorOf(q) !== s.turn) moves.push({ from: from, to: t });
                                break;
                            }
                            r1 += dirs[i][0]; c1 += dirs[i][1];
                        }
                    }
                }
            }
            return moves;
        }
        function apply(s, m) {
            var n = clone(s), b = n.b, p = b[m.from];
            b[m.to] = m.promo ? (s.turn === "w" ? "Q" : "q") : p;
            b[m.from] = null;
            if (m.ep) b[m.to + (s.turn === "w" ? 8 : -8)] = null;
            if (m.castle === "K") { b[61] = b[63]; b[63] = null; }
            if (m.castle === "Q") { b[59] = b[56]; b[56] = null; }
            if (m.castle === "k") { b[5] = b[7];  b[7] = null; }
            if (m.castle === "q") { b[3] = b[0];  b[0] = null; }
            n.ep = m.dbl ? (m.from + m.to) / 2 : -1;
            if (p === "K") { n.castle.K = false; n.castle.Q = false; }
            if (p === "k") { n.castle.k = false; n.castle.q = false; }
            if (m.from === 63 || m.to === 63) n.castle.K = false;
            if (m.from === 56 || m.to === 56) n.castle.Q = false;
            if (m.from === 7  || m.to === 7)  n.castle.k = false;
            if (m.from === 0  || m.to === 0)  n.castle.q = false;
            n.turn = s.turn === "w" ? "b" : "w";
            return n;
        }
        function legalMoves(s) {
            var res = [], ms = pseudoMoves(s);
            for (var i = 0; i < ms.length; i++) {
                var n = apply(s, ms[i]);
                if (!attacked(n.b, kingPos(n.b, s.turn === "w"), s.turn === "w" ? "b" : "w"))
                    res.push(ms[i]);
            }
            return res;
        }
        function evalState(s) {
            var score = 0;
            for (var i = 0; i < 64; i++) {
                var p = s.b[i];
                if (!p) continue;
                var white = colorOf(p) === "w", pt = p.toLowerCase(), v = VAL[pt];
                if (pt !== "k") v += CENTER[i];
                if (pt === "p") v += white ? (6 - Math.floor(i / 8)) * 4 : (Math.floor(i / 8) - 1) * 4;
                score += white ? v : -v;
            }
            return score;
        }
        function orderScore(s, m) {
            var t = s.b[m.to], v = t ? VAL[t.toLowerCase()] * 10 : 0;
            if (m.ep) v = 1000;
            if (m.promo) v += 8000;
            return v;
        }
        function search(s, depth, alpha, beta) {
            if (depth === 0) return (s.turn === "w" ? 1 : -1) * evalState(s);
            var moves = legalMoves(s);
            if (!moves.length) return inCheck(s) ? -100000 - depth : 0;
            moves.sort(function (a, b) { return orderScore(s, b) - orderScore(s, a); });
            var best = -Infinity;
            for (var i = 0; i < moves.length; i++) {
                var v = -search(apply(s, moves[i]), depth - 1, -beta, -alpha);
                if (v > best) best = v;
                if (best > alpha) alpha = best;
                if (alpha >= beta) break;
            }
            return best;
        }
        function bestMove(s, depth) {
            var moves = legalMoves(s);
            if (!moves.length) return null;
            moves.sort(function (a, b) { return orderScore(s, b) - orderScore(s, a); });
            var best = -Infinity, list = [], alpha = -Infinity;
            for (var i = 0; i < moves.length; i++) {
                var v = -search(apply(s, moves[i]), depth - 1, -Infinity, -alpha);
                v += Math.random() * 10 - 5;
                if (v > best) { best = v; list = [moves[i]]; }
                else if (v > best - 8) list.push(moves[i]);
                alpha = Math.max(alpha, best - 8);
            }
            return list[Math.floor(Math.random() * list.length)];
        }
        function chessRender() {
            var s = chessHist[chessHist.length - 1], html = "";
            var FILES = "abcdefgh";
            for (var r = 0; r < 8; r++) {
                html += "<tr><td class=\"coord\">" + (8 - r) + "</td>";
                for (var c = 0; c < 8; c++) {
                    var i = sq(r, c);
                    var cls = "sq " + (((r + c) % 2) ? "dark" : "light");
                    if (chessSel && chessSel.from === i) cls += " sel";
                    if (chessSel && chessSel.to.indexOf(i) >= 0) cls += " target";
                    if (chessLastMove && (chessLastMove.from === i || chessLastMove.to === i)) cls += " last";
                    var p = s.b[i];
                    var piece = p ? '<span class="pc ' + (colorOf(p) === "w" ? "white" : "black") +
                        '">' + GLYPH[p.toLowerCase()] + "</span>" : "";
                    html += '<td class="' + cls + '" data-i="' + i + '">' + piece + "</td>";
                }
                html += "<td class=\"coord\"></td></tr>";
            }
            html += "<tr><td class=\"coord\"></td>";
            for (var c2 = 0; c2 < 8; c2++) html += "<td class=\"coord cf\">" + FILES[c2] + "</td>";
            html += "<td class=\"coord\"></td></tr>";
            boardEl.innerHTML = html;
        }
        function chessUpdateStatus() {
            if (chessMode === "net") return;
            var s = chessHist[chessHist.length - 1];
            var moves = legalMoves(s);
            if (!moves.length) {
                chessOver = true;
                NetMusicStop();
                if (inCheck(s)) {
                    statusEl.textContent = chessMode === "pc"
                        ? (s.turn === "w" ? "Мат! Победил компьютер." : "Мат! Вы победили.")
                        : (s.turn === "w" ? "Мат! Победили чёрные." : "Мат! Победили белые.");
                    scoreAdd(s.turn === "w" ? "b" : "w");
                } else {
                    statusEl.textContent = "Пат — ничья.";
                    scoreAdd(null);
                }
            } else {
                chessOver = false;
                statusEl.textContent = (inCheck(s) ? "Шах! " : "") +
                    (s.turn === "w" ? "Ход белых (вы)" :
                     (chessMode === "pc" ? "Ход чёрных (компьютер)" : "Ход чёрных"));
            }
            updateScoreLine();
        }
        function chessSoundAfter(prev, m) {
            if (chessOver) {
                if (inCheck(chessHist[chessHist.length - 1])) ChessSnd.mate();
                else ChessSnd.draw();
                return;
            }
            if (prev.b[m.to] || m.ep) ChessSnd.capture();
            else ChessSnd.move();
            if (inCheck(chessHist[chessHist.length - 1])) ChessSnd.check();
        }
        function chessDoMove(m) {
            var s0 = chessHist[chessHist.length - 1];
            var n = apply(s0, m);
            chessHist.push(n);
            chessLastMove = m; chessSel = null;
            chessRender(); chessUpdateStatus();
            chessSoundAfter(s0, m);
            if (!chessOver && chessMode === "pc" && n.turn === "b") {
                chessBusy = true;
                statusEl.textContent = "Компьютер думает...";
                var g = chessGen;
                setTimeout(function () { aiMove(g); }, 80);
            }
        }
        function aiMove(g) {
            if (g !== chessGen) { chessBusy = false; return; }
            var s = chessHist[chessHist.length - 1];
            var m = bestMove(s, AI_DEPTH);
            chessBusy = false;
            if (!m) { chessUpdateStatus(); return; }
            var n = apply(s, m);
            chessHist.push(n);
            chessLastMove = m;
            chessRender(); chessUpdateStatus();
            chessSoundAfter(s, m);
        }
        boardEl.addEventListener("click", function (e) {
            var td = e.target.closest ? e.target.closest("td") : e.target;
            if (!td || !td.getAttribute || chessBusy || chessOver) return;
            ChessSnd.unlock();
            var i = +td.getAttribute("data-i");
            if (isNaN(i)) return;
            var s = chessHist[chessHist.length - 1];
            var p = s.b[i];
            if (chessMode === "net") { netClick(i, s, p); return; }
            var myColor = chessMode === "hs" ? s.turn : "w";
            if (chessSel) {
                for (var k = 0; k < chessSel.to.length; k++)
                    if (chessSel.to[k] === i) { chessDoMove(chessSel.moves[k]); return; }
            }
            if (p && colorOf(p) === myColor && s.turn === myColor) {
                var ms = legalMoves(s).filter(function (x) { return x.from === i; });
                chessSel = { from: i, to: ms.map(function (x) { return x.to; }), moves: ms };
                if (ms.length) ChessSnd.select();
            } else chessSel = null;
            chessRender();
        });

        /* ---------- счёт побед ---------- */
        function getLocalScore() {
            try {
                var v = JSON.parse(localStorage.getItem("chessScore"));
                return v || { w: 0, b: 0, d: 0 };
            } catch (e) { return { w: 0, b: 0, d: 0 }; }
        }
        function scoreAdd(winner) {
            if (chessMode === "net" || chessScored) return;
            chessScored = true;
            var sc = getLocalScore();
            if (winner === "w") sc.w++; else if (winner === "b") sc.b++; else sc.d++;
            try { localStorage.setItem("chessScore", JSON.stringify(sc)); } catch (e) {}
        }
        function updateScoreLine() {
            var el = document.getElementById("chessScoreLine");
            if (!el || chessMode === "net") return;
            var sc = getLocalScore();
            el.textContent = "Победы — белые: " + sc.w + " · ничьи: " + sc.d + " · чёрные: " + sc.b;
        }

        /* ---------- шахматы по сети ---------- */
        function pageName() {
            var m = location.pathname.match(/[^\/]+$/);
            return m ? m[0] : "WebForm4.aspx";
        }
        /* ---------- переписка сетевой партии ---------- */
        var netChatSeen = 0;
        function netChatReset() {
            netChatSeen = 0;
            var log = document.getElementById("netChatLog");
            if (log) log.innerHTML = "";
        }
        function NetChatApply(chat) {
            var log = document.getElementById("netChatLog");
            if (!log) return;
            for (var i = 0; i < chat.length; i++) {
                var parts = String(chat[i]).split("|");
                if (parts.length < 3) continue;
                var id = parseInt(parts[0], 10) || 0;
                if (id <= netChatSeen) continue;
                netChatSeen = id;
                var who = parts[1] === "w" ? "Белые" : "Чёрные";
                if (netRole && parts[1] === netRole) who = "Вы";
                var div = document.createElement("div");
                div.textContent = who + ": " + parts.slice(2).join("|");
                log.appendChild(div);
            }
            while (log.childNodes.length > 200) log.removeChild(log.firstChild);
            log.scrollTop = log.scrollHeight;
        }
        function netChatSend() {
            var inp = document.getElementById("netChatInput");
            var t = (inp.value || "").trim();
            if (!t || !netCode) return;
            inp.value = "";
            netReq("netchat&code=" + encodeURIComponent(netCode) + "&text=" + encodeURIComponent(t), function (d) {
                if (!d || !d.ok) {
                    netInfoEl.textContent = "Сообщение не отправлено: " + ((d && d.err) || "сервер не ответил");
                }
            });
        }

        /* ---------- расслабляющая музыка сетевой партии ---------- */
        /* Тихий эмбиент: мягкие аккордовые подложки + редкие ноты пентатоники с эхом.
           Генерируется прямо в браузере (Web Audio API), внешних файлов нет. */
        var musicOn = false, musicCtx = null, musicMaster = null;
        var musicStepTimer = null, musicChordIdx = 0;
        var MUSIC_STEP = 8000; // мс на аккорд

        function musicGetCtx() {
            if (!musicCtx) {
                var AC = window.AudioContext || window.webkitAudioContext;
                if (!AC) return null;
                musicCtx = new AC();
                musicMaster = musicCtx.createGain();
                musicMaster.gain.value = 0;
                musicMaster.connect(musicCtx.destination);
                // мягкое эхо: сухой сигнал + задержанная копия
                var delay = musicCtx.createDelay(2);
                delay.delayTime.value = 0.4;
                var fb = musicCtx.createGain(); fb.gain.value = 0.35;
                var wet = musicCtx.createGain(); wet.gain.value = 0.5;
                musicMaster.connect(delay);
                delay.connect(fb); fb.connect(delay);
                delay.connect(wet); wet.connect(musicCtx.destination);
            }
            if (musicCtx.state === "suspended") musicCtx.resume();
            return musicCtx;
        }
        function musicPad(chord, t, dur) {
            for (var i = 0; i < chord.length; i++) {
                var o = musicCtx.createOscillator(), gn = musicCtx.createGain();
                o.type = "triangle";
                o.frequency.value = chord[i];
                gn.gain.setValueAtTime(0.0001, t);
                gn.gain.linearRampToValueAtTime(0.045, t + dur * 0.4);
                gn.gain.linearRampToValueAtTime(0.0001, t + dur);
                o.connect(gn); gn.connect(musicMaster);
                o.start(t); o.stop(t + dur + 0.1);
            }
        }
        function musicNote(t) {
            var scale = [220, 261.63, 293.66, 329.63, 392, 440, 523.25]; // ля-минорная пентатоника + до
            var f = scale[Math.floor(Math.random() * scale.length)];
            var o = musicCtx.createOscillator(), gn = musicCtx.createGain();
            o.type = "sine";
            o.frequency.value = f;
            gn.gain.setValueAtTime(0.0001, t);
            gn.gain.linearRampToValueAtTime(0.06, t + 0.08);
            gn.gain.exponentialRampToValueAtTime(0.001, t + 1.8);
            o.connect(gn); gn.connect(musicMaster);
            o.start(t); o.stop(t + 2);
        }
        function musicStep() {
            var ctx = musicGetCtx();
            if (!ctx || !musicOn) return;
            var t = ctx.currentTime + 0.05;
            var chords = [
                [110, 164.81, 220, 261.63],    // Am
                [87.31, 130.81, 174.61, 220],  // F
                [98, 146.83, 196, 246.94],     // G
                [130.81, 164.81, 196, 246.94]  // C
            ];
            musicPad(chords[musicChordIdx % chords.length], t, MUSIC_STEP / 1000 + 0.5);
            musicChordIdx++;
            var n = 3 + Math.floor(Math.random() * 3);
            for (var i = 0; i < n; i++) musicNote(t + Math.random() * (MUSIC_STEP / 1000 - 0.8));
        }
        function musicToggle() {
            if (!musicOn) {
                var ctx = musicGetCtx();
                if (!ctx) { netInfoEl.textContent = "Браузер не поддерживает звук"; return; }
                musicOn = true;
                var t = ctx.currentTime;
                musicMaster.gain.cancelScheduledValues(t);
                musicMaster.gain.setValueAtTime(musicMaster.gain.value, t);
                musicMaster.gain.linearRampToValueAtTime(0.9, t + 1.5);
                musicStep();
                if (musicStepTimer) clearInterval(musicStepTimer);
                musicStepTimer = setInterval(musicStep, MUSIC_STEP);
                document.getElementById("netMusicBtn").textContent = "Музыка: вкл";
            } else {
                NetMusicStop();
            }
        }
        function NetMusicStop() {
            musicOn = false;
            if (musicStepTimer) { clearInterval(musicStepTimer); musicStepTimer = null; }
            if (musicCtx && musicMaster) {
                var t = musicCtx.currentTime;
                musicMaster.gain.cancelScheduledValues(t);
                musicMaster.gain.setValueAtTime(musicMaster.gain.value, t);
                musicMaster.gain.linearRampToValueAtTime(0.0001, t + 1.2);
            }
            var b = document.getElementById("netMusicBtn");
            if (b) b.textContent = "Музыка: выкл";
        }

        function netReq(params, cb) {
            var x = new XMLHttpRequest();
            x.open("GET", pageName() + "?op=" + params + "&t=" + (new Date().getTime()), true);
            x.onreadystatechange = function () {
                if (x.readyState !== 4 || x.status !== 200) return;
                var d;
                try { d = JSON.parse(x.responseText); } catch (e) { return; }
                if (cb) cb(d);
            };
            x.send();
        }
        function netStop() {
            if (netTimer) { clearInterval(netTimer); netTimer = null; }
            netLastCount = -1;
        }
        function netStartPoll() {
            netStop();
            netTimer = setInterval(netPoll, 1800);
        }
        function netPoll() {
            if (chessMode !== "net" || !netCode) return;
            if (document.hidden) return;
            netReq("poll&code=" + encodeURIComponent(netCode), function (d) {
                if (!d || !d.ok) return;
                if (d.chat && d.chat.length) NetChatApply(d.chat);
                if (d.count !== netLastCount) { netLastCount = d.count; applyNetState(d); }
            });
        }
        function parseNetState(d) {
            var b = [];
            var str = (d && typeof d.board === "string") ? d.board : "";
            for (var i = 0; i < 64; i++) b.push(str.charAt(i) === "." ? null : str.charAt(i));
            var castle = (d && d.castle) ? d.castle : "";
            return {
                b: b,
                turn: (d && d.turn) || "w",
                castle: {
                    K: castle.indexOf("K") >= 0, Q: castle.indexOf("Q") >= 0,
                    k: castle.indexOf("k") >= 0, q: castle.indexOf("q") >= 0
                },
                ep: (d && typeof d.ep === "number") ? d.ep : -1
            };
        }
        function applyNetState(d) {
            var prev = chessHist.length ? chessHist[chessHist.length - 1] : null;
            chessHist = [parseNetState(d)];
            chessSel = null;
            chessOver = !!d.over;
            if (d.lastFrom >= 0 && d.lastTo >= 0) {
                chessLastMove = { from: d.lastFrom, to: d.lastTo };
                if (prev && prev.b && prev.b[d.lastFrom]) {
                    if (prev.b[d.lastTo]) ChessSnd.capture(); else ChessSnd.move();
                }
            } else chessLastMove = null;
            chessRender();
            var sc = "Победы — белые: " + (d.wscore || 0) + " · ничьи: " + (d.dscore || 0) + " · чёрные: " + (d.bscore || 0);
            var line = document.getElementById("chessScoreLine");
            if (line) line.textContent = sc;
            if (chessOver) {
                NetMusicStop();
                if (d.over === 3) { statusEl.textContent = "Ничья (пат). " + sc; ChessSnd.draw(); }
                else if (d.over === 1) { statusEl.textContent = "Мат! Победили белые. " + sc; ChessSnd.mate(); }
                else { statusEl.textContent = "Мат! Победили чёрные. " + sc; ChessSnd.mate(); }
            } else if ((d.players || 0) < 2) {
                statusEl.textContent = "Ожидаем соперника... Код: " + (netCode || d.code);
            } else {
                statusEl.textContent = (inCheck(chessHist[0]) ? "Шах! " : "") +
                    (d.turn === "w" ? "Ход белых" : "Ход чёрных") + ". " + sc;
            }
        }
        function netCreate() {
            ChessSnd.unlock();
            netInfoEl.textContent = "Создаём партию...";
            netReq("create", function (d) {
                if (!d || !d.ok) { netInfoEl.textContent = "Ошибка: " + ((d && d.err) || "сервер не ответил"); return; }
                netCode = d.code; netRole = d.role || "w"; netLastCount = d.count;
                netChatSeen = 0;
                document.getElementById("netChatBox").style.display = "block";
                applyNetState(d);
                netInfoEl.textContent = "Код партии: " + netCode + " — вы играете белыми";
                netStartPoll();
            });
        }
        function netJoin() {
            var inp = document.getElementById("netCodeInput");
            var code = (inp.value || "").trim().toUpperCase();
            if (!code) { netInfoEl.textContent = "Введите код партии"; return; }
            ChessSnd.unlock();
            netInfoEl.textContent = "Присоединяемся...";
            netReq("join&code=" + encodeURIComponent(code), function (d) {
                if (!d || !d.ok) { netInfoEl.textContent = "Ошибка: " + ((d && d.err) || "сервер не ответил"); return; }
                netCode = d.code; netRole = d.role || "b"; netLastCount = d.count;
                netChatSeen = 0;
                document.getElementById("netChatBox").style.display = "block";
                applyNetState(d);
                netInfoEl.textContent = "Вы играете " + (netRole === "w" ? "белыми" : "чёрными");
                netStartPoll();
            });
        }
        function netSendMove(from, to, promo) {
            netReq("move&code=" + encodeURIComponent(netCode) +
                   "&from=" + from + "&to=" + to + (promo ? "&promo=q" : ""), function (d) {
                if (!d || !d.ok) {
                    netInfoEl.textContent = (d && d.err) || "Ход отклонён";
                    if (d && d.board) { netLastCount = d.count; applyNetState(d); }
                    return;
                }
                netLastCount = d.count;
                applyNetState(d);
            });
        }
        function netClick(i, s, p) {
            if (!netCode || !netRole || chessOver) return;
            if (s.turn !== netRole) return;
            if (chessSel) {
                var idx = chessSel.to.indexOf(i);
                if (idx >= 0) {
                    var mv = chessSel.moves[idx];
                    chessSel = null; chessRender();
                    netSendMove(mv.from, mv.to, mv.promo);
                    return;
                }
            }
            if (p && colorOf(p) === netRole) {
                var ms = legalMoves(s).filter(function (x) { return x.from === i; });
                chessSel = { from: i, to: ms.map(function (x) { return x.to; }), moves: ms };
                if (ms.length) ChessSnd.select();
            } else chessSel = null;
            chessRender();
        }

        function setChessMode(m) {
            chessMode = m;
            netStop();
            netCode = null; netRole = null; chessScored = false;
            document.getElementById("netPanel").style.display = (m === "net") ? "block" : "none";
            document.getElementById("netChatBox").style.display = "none";
            netChatReset();
            NetMusicStop();
            document.getElementById("btnUndoMove").disabled = (m === "net");
            netInfoEl.textContent = "";
            chessGen++; chessBusy = false; chessOver = false; chessSel = null; chessLastMove = null;
            chessHist = [startState()];
            chessRender();
            if (m === "net") statusEl.textContent = "Создайте партию или введите код соперника";
            else chessUpdateStatus();
            updateScoreLine();
        }
        document.getElementById("selMode").onchange = function () { setChessMode(this.value); };
        document.getElementById("btnNetCreate").onclick = netCreate;
        document.getElementById("btnNetJoin").onclick = netJoin;
        document.getElementById("netChatSend").onclick = netChatSend;
        document.getElementById("netChatInput").onkeydown = function (e) {
            if (e.key === "Enter" || e.keyCode === 13) netChatSend();
        };
        document.getElementById("netMusicBtn").onclick = musicToggle;
        document.getElementById("btnScoreReset").onclick = function () {
            if (chessMode === "net" && netCode) {
                netReq("resetscore&code=" + encodeURIComponent(netCode), function (d) {
                    if (d && d.ok) { netLastCount = d.count; applyNetState(d); }
                });
                return;
            }
            try { localStorage.removeItem("chessScore"); } catch (e) {}
            updateScoreLine();
        };

        document.getElementById("btnNewGame").onclick = function () {
            chessGen++; chessBusy = false; chessOver = false; chessSel = null; chessLastMove = null; chessScored = false;
            if (chessMode === "net") {
                netStop(); netCode = null; netRole = null;
                netInfoEl.textContent = "";
                chessHist = [startState()]; chessRender();
                statusEl.textContent = "Создайте партию или введите код соперника";
                updateScoreLine();
                return;
            }
            chessHist = [startState()];
            chessRender(); chessUpdateStatus();
        };
        document.getElementById("btnUndoMove").onclick = function () {
            if (chessMode === "net" || chessBusy || chessHist.length < 2) return;
            chessGen++; chessScored = false;
            chessHist.pop();
            if (chessMode === "pc" && chessHist.length > 1 && chessHist[chessHist.length - 1].turn === "b") chessHist.pop();
            chessSel = null; chessLastMove = null; chessOver = false;
            chessRender(); chessUpdateStatus();
        };
        document.getElementById("selDepth").onchange = function () { AI_DEPTH = +this.value; };

        chessHist = [startState()];
        chessRender();
        chessUpdateStatus();
        updateScoreLine();

        /* ==================================================
           ЛОВЛЯ МЯЧЕЙ
           ================================================== */
        var BallsSnd = (function () {
            var actx = null;
            var muted = false;
            function getCtx() {
                if (!actx) {
                    var AC = window.AudioContext || window.webkitAudioContext;
                    if (!AC) return null;
                    actx = new AC();
                }
                if (actx.state === 'suspended') actx.resume();
                return actx;
            }
            function tone(freq, dur, type, vol, slideTo) {
                if (muted) return;
                var a = getCtx(); if (!a) return;
                var t = a.currentTime;
                var o = a.createOscillator(), g = a.createGain();
                o.type = type || 'sine';
                o.frequency.setValueAtTime(freq, t);
                if (slideTo) o.frequency.exponentialRampToValueAtTime(slideTo, t + dur);
                g.gain.setValueAtTime(vol, t);
                g.gain.exponentialRampToValueAtTime(0.001, t + dur);
                o.connect(g); g.connect(a.destination);
                o.start(t); o.stop(t + dur);
            }
            function pop(vol) {
                if (muted) return;
                var a = getCtx(); if (!a) return;
                var t = a.currentTime;
                var o = a.createOscillator(), g = a.createGain();
                o.type = 'sine';
                o.frequency.setValueAtTime(420, t);
                o.frequency.exponentialRampToValueAtTime(950, t + 0.08);
                g.gain.setValueAtTime(vol, t);
                g.gain.exponentialRampToValueAtTime(0.001, t + 0.1);
                o.connect(g); g.connect(a.destination);
                o.start(t); o.stop(t + 0.12);
            }
            function noise(dur, vol) {
                if (muted) return;
                var a = getCtx(); if (!a) return;
                var len = Math.max(1, Math.floor(a.sampleRate * dur));
                var buf = a.createBuffer(1, len, a.sampleRate);
                var d = buf.getChannelData(0);
                for (var i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / len);
                var s = a.createBufferSource(); s.buffer = buf;
                var g = a.createGain(); g.gain.value = vol;
                s.connect(g); g.connect(a.destination); s.start();
            }
            return {
                unlock:   function () { getCtx(); },
                setMuted: function (v) { muted = v; },
                caught:   function () { pop(0.22); tone(660, 0.08, 'triangle', 0.08); },
                missed:   function () { tone(220, 0.18, 'sawtooth', 0.10, 110); },
                cup:      function () {
                    var notes = [523, 659, 784, 1047];
                    for (var i = 0; i < notes.length; i++)
                        (function (f, t) {
                            setTimeout(function () { tone(f, 0.15, 'triangle', 0.14); }, t);
                        })(notes[i], i * 90);
                },
                rocket:   function () { noise(0.35, 0.12); tone(120, 0.35, 'sawtooth', 0.06, 60); },
                over:     function () {
                    var notes = [392, 330, 262, 196];
                    for (var i = 0; i < notes.length; i++)
                        (function (f, t) {
                            setTimeout(function () { tone(f, 0.28, 'square', 0.12); }, t);
                        })(notes[i], i * 200);
                },
                win:      function () {
                    var notes = [523, 659, 784, 1047, 784, 1047, 1319];
                    for (var i = 0; i < notes.length; i++)
                        (function (f, t) {
                            setTimeout(function () { tone(f, 0.3, 'triangle', 0.15); }, t);
                        })(notes[i], i * 170);
                }
            };
        })();

        var BallsMusic = (function () {
            var actx = null, timer = null, step = 0, nextTime = 0;
            var STEP = 60 / 126 / 2;
            function midi(n) { return 440 * Math.pow(2, (n - 69) / 12); }
            var LEAD = [76, 0, 79, 0, 81, 0, 79, 0,
                        76, 0, 74, 0, 72, 0, 74, 0,
                        72, 0, 76, 0, 77, 0, 76, 0,
                        74, 0, 67, 0, 71, 0, 74, 0];
            var BASS = [48, 48, 43, 43, 45, 45, 41, 43];
            function getCtx() {
                if (!actx) {
                    var AC = window.AudioContext || window.webkitAudioContext;
                    if (!AC) return null;
                    actx = new AC();
                }
                if (actx.state === 'suspended') actx.resume();
                return actx;
            }
            function note(freq, t, dur, type, vol) {
                var o = actx.createOscillator(), g = actx.createGain();
                o.type = type;
                o.frequency.setValueAtTime(freq, t);
                g.gain.setValueAtTime(0.0001, t);
                g.gain.linearRampToValueAtTime(vol, t + 0.02);
                g.gain.exponentialRampToValueAtTime(0.001, t + dur);
                o.connect(g); g.connect(actx.destination);
                o.start(t); o.stop(t + dur + 0.05);
            }
            function tick(t, vol) {
                var len = Math.max(1, Math.floor(actx.sampleRate * 0.04));
                var buf = actx.createBuffer(1, len, actx.sampleRate);
                var d = buf.getChannelData(0);
                for (var i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / len);
                var s = actx.createBufferSource(); s.buffer = buf;
                var g = actx.createGain();
                g.gain.value = vol;
                s.connect(g); g.connect(actx.destination); s.start(t);
            }
            function schedule() {
                while (nextTime < actx.currentTime + 0.3) {
                    var lead = LEAD[step % 32];
                    if (lead) note(midi(lead), nextTime, STEP * 0.9, 'triangle', 0.10);
                    if (step % 2 === 0)
                        note(midi(BASS[(step / 2) % 8]), nextTime, STEP * 1.7, 'sine', 0.13);
                    tick(nextTime, step % 4 === 2 ? 0.06 : 0.025);
                    nextTime += STEP;
                    step++;
                }
            }
            return {
                start: function () {
                    if (!getCtx()) return;
                    if (timer) return;
                    nextTime = actx.currentTime + 0.1;
                    timer = setInterval(schedule, 60);
                    schedule();
                },
                stop: function () {
                    if (timer) { clearInterval(timer); timer = null; }
                }
            };
        })();

        var Balls = (function () {
            var canvas = document.getElementById('catchCanvas');
            var ctx = canvas.getContext('2d');
            var scoreEl = document.getElementById('score');
            var cupsEl = document.getElementById('cups');
            var finalScoreEl = document.getElementById('finalScore');
            var gameOverScreen = document.getElementById('gameOverScreen');
            var winScreen = document.getElementById('winScreen');
            var musicEl = document.getElementById('musicOn');

            var basket = { x: canvas.width / 2 - 40, y: canvas.height - 80, w: 80, h: 40, speed: 8 };
            var balls = [];
            var score = 0;
            var cups = 0;
            var missed = 0;
            var baseSpeed = 1.5;
            var levelSpeedStep = 0.15;
            var frame = 0;
            var rafId = null;
            var lastTs = 0;
            var spawnAcc = 0;
            var rockets = [];
            var gameStarted = false;
            var keys = {};
            var ballColors = ['#FF6B6B', '#4ECDC4', '#45B7D1', '#FFA07A', '#98D8C8', '#F7DC6F', '#BB8FCE', '#5DADE2', '#EC7063'];
            var WIN_CUPS = 10;

            function showScorePopup(x, y) {
                var popup = document.createElement('div');
                popup.className = 'spark';
                popup.style.left = x + 'px';
                popup.style.top = y + 'px';
                popup.style.transform = 'translate(-50%, -50%)';
                popup.style.color = '#fff';
                popup.textContent = '+1';
                popup.style.fontSize = '36px';
                popup.style.fontWeight = '900';
                popup.style.position = 'fixed';
                popup.style.pointerEvents = 'none';
                popup.style.textShadow = '0 0 10px rgba(0,0,0,0.8)';
                popup.style.animation = 'popAndFade 0.8s ease-out forwards';
                document.body.appendChild(popup);
                setTimeout(function () {
                    if (popup.parentNode) popup.parentNode.removeChild(popup);
                }, 800);
            }

            function startGame() {
                stop();
                gameStarted = true;
                gameOverScreen.style.display = 'none';
                winScreen.style.display = 'none';
                score = 0; cups = 0; missed = 0; frame = 0;
                baseSpeed = 1.5;
                balls = [];
                rockets = [];
                scoreEl.textContent = score;
                cupsEl.textContent = cups;
                basket.x = canvas.width / 2 - 40;
                lastTs = 0;
                spawnAcc = 1000; /* первый мяч появляется сразу, как и раньше */
                rafId = requestAnimationFrame(frameLoop);
                BallsSnd.unlock();
                if (!musicEl || musicEl.checked) BallsMusic.start();
                window.addEventListener('keydown', handleKeyDown);
                window.addEventListener('keyup', handleKeyUp);
            }

            function frameLoop(ts) {
                rafId = requestAnimationFrame(frameLoop);
                if (!lastTs) lastTs = ts;
                var dt = ts - lastTs;
                lastTs = ts;
                if (dt > 50) dt = 50; /* после сворачивания вкладки не даём мячам прыгать */
                gameStep(dt / (1000 / 60));
            }

            function gameStep(k) {
                frame++;
                ctx.clearRect(0, 0, canvas.width, canvas.height);
                var currentLevel = Math.floor(score / 50) + 1;
                var currentSpeed = baseSpeed + (currentLevel - 1) * levelSpeedStep;

                spawnAcc += k * (1000 / 60);
                if (spawnAcc >= Math.max(30, 60 - score) * (1000 / 60)) {
                    spawnAcc = 0;
                    var side = Math.random() < 0.5 ? -1 : 1;
                    balls.push({
                        x: canvas.width / 2,
                        y: -20,
                        r: 20,
                        vx: side * (Math.random() * 2 + 1),
                        vy: currentSpeed,
                        color: ballColors[Math.floor(Math.random() * ballColors.length)]
                    });
                }

                for (var bi = balls.length - 1; bi >= 0; bi--) {
                    var ball = balls[bi];
                    ball.x += ball.vx * k;
                    ball.y += ball.vy * k;
                    if (ball.x - ball.r < 0 || ball.x + ball.r > canvas.width) {
                        ball.vx = -ball.vx;
                        ball.x = Math.max(ball.r, Math.min(canvas.width - ball.r, ball.x));
                    }
                    if (ball.y + ball.r > basket.y && ball.y - ball.r < basket.y + basket.h) {
                        if (ball.x > basket.x && ball.x < basket.x + basket.w) {
                            score++;
                            scoreEl.textContent = score;
                            showScorePopup(ball.x, ball.y);
                            BallsSnd.caught();
                            if (score % 50 === 0) {
                                cups++;
                                cupsEl.textContent = cups;
                                BallsSnd.cup();
                                for (var i = 0; i < cups; i++) launchRocket(i);
                                if (cups >= WIN_CUPS) { winGame(); return; }
                            }
                            balls.splice(bi, 1);
                            continue;
                        }
                    }
                    if (ball.y - ball.r > canvas.height) {
                        missed++;
                        BallsSnd.missed();
                        balls.splice(bi, 1);
                        if (missed >= 3) { endGame(); return; }
                        continue;
                    }
                    ctx.beginPath();
                    ctx.fillStyle = ball.color;
                    ctx.arc(ball.x, ball.y, ball.r, 0, Math.PI * 2);
                    ctx.fill();
                    ctx.strokeStyle = '#222';
                    ctx.lineWidth = 3;
                    ctx.stroke();
                }

                if (keys.ArrowLeft && basket.x > 0) basket.x -= basket.speed * k;
                if (keys.ArrowRight && basket.x + basket.w < canvas.width) basket.x += basket.speed * k;

                ctx.fillStyle = '#8b4513';
                ctx.fillRect(basket.x, basket.y, basket.w, basket.h);
                ctx.fillStyle = '#d2691e';
                ctx.fillRect(basket.x, basket.y - 10, basket.w, 10);
                ctx.fillStyle = '#000';
                ctx.fillRect(basket.x + basket.w / 2 - 3, basket.y + basket.h, 6, 20);

                rockets.forEach(function (rocket) {
                    if (!rocket.launched) return;
                    rocket.y -= 4 * k;
                    ctx.save();
                    ctx.translate(rocket.x, rocket.y);
                    ctx.fillStyle = '#333';
                    ctx.fillRect(-6, 0, 12, 40);
                    if (rocket.twoStage) {
                        ctx.fillStyle = '#ff4500'; ctx.beginPath(); ctx.moveTo(-10, 40); ctx.lineTo(0, 55); ctx.lineTo(10, 40); ctx.fill();
                        ctx.fillStyle = '#ffa500'; ctx.beginPath(); ctx.moveTo(-6, 55); ctx.lineTo(0, 70); ctx.lineTo(6, 55); ctx.fill();
                    } else {
                        ctx.fillStyle = '#ff4500'; ctx.beginPath(); ctx.moveTo(-10, 40); ctx.lineTo(0, 60); ctx.lineTo(10, 40); ctx.fill();
                    }
                    ctx.restore();
                    if (rocket.y < -50) rocket.launched = false;
                });
            }

            function launchRocket(index) {
                if (rockets.length >= 10) return;
                rockets.push({
                    x: canvas.width / 2 - 40 + (index * 20) - ((cups - 1) * 10),
                    y: canvas.height - 60,
                    launched: true,
                    twoStage: (cups >= WIN_CUPS)
                });
                BallsSnd.rocket();
            }
            function endGame() {
                stop();
                BallsSnd.over();
                finalScoreEl.textContent = score;
                gameOverScreen.style.display = 'flex';
                rockets = [];
            }
            function winGame() {
                stop();
                BallsSnd.win();
                winScreen.style.display = 'flex';
                rockets = [];
            }
            function resetGame() {
                if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
                balls = [];
                rockets = [];
                frame = 0;
                basket.x = canvas.width / 2 - 40;
            }
            function handleKeyDown(e) {
                if (e.key === 'ArrowLeft') keys.ArrowLeft = true;
                if (e.key === 'ArrowRight') keys.ArrowRight = true;
                if (e.key === 'F5') { e.preventDefault(); if (gameStarted) { resetGame(); startGame(); } }
            }
            function handleKeyUp(e) {
                if (e.key === 'ArrowLeft') keys.ArrowLeft = false;
                if (e.key === 'ArrowRight') keys.ArrowRight = false;
            }
            function stop() {
                gameStarted = false;
                if (rafId) { cancelAnimationFrame(rafId); rafId = null; }
                BallsMusic.stop();
                window.removeEventListener('keydown', handleKeyDown);
                window.removeEventListener('keyup', handleKeyUp);
            }
            if (musicEl) {
                musicEl.addEventListener('change', function () {
                    var on = musicEl.checked;
                    BallsSnd.setMuted(!on);
                    if (!on) {
                        BallsMusic.stop();
                    } else if (gameStarted) {
                        BallsSnd.unlock();
                        BallsMusic.start();
                    }
                });
            }
            document.querySelectorAll('.restartBtn').forEach(function (btn) {
                btn.addEventListener('click', function () { resetGame(); startGame(); });
            });
            /* ---------- мобильные кнопки ---------- */
            var catchPanel = document.getElementById('catchMobilePanel');
            if (catchPanel) {
                var bindHold = function (btn, key) {
                    btn.addEventListener('pointerdown', function (e) {
                        e.preventDefault();
                        BallsSnd.unlock();
                        keys[key] = true;
                    });
                    ['pointerup', 'pointercancel', 'pointerleave'].forEach(function (ev) {
                        btn.addEventListener(ev, function () { keys[key] = false; });
                    });
                };
                bindHold(document.getElementById('catchMvLeft'), 'ArrowLeft');
                bindHold(document.getElementById('catchMvRight'), 'ArrowRight');
            }

            return { start: startGame, stop: stop };
        })();

        /* ==================================================
           СПАСИ ДОМА: управление стрелками, пробел — стрельба,
           выбор персонажа и найм — мышкой
           ================================================== */
        var Defend = (function () {
            var canvas = document.getElementById('defendCanvas');
            if (!canvas) return { start: function () {}, stop: function () {} };
            var ctx = canvas.getContext('2d');
            var W = canvas.width, H = canvas.height;

            var GROUND_Y = 328, HOUSE_W = 72, HOUSE_H = 58;

            var SEASONS = [
                { name: 'Зима',  sky1: '#9db8d8', sky2: '#eaf3fc', ground: '#eef4fb', ground2: '#cfdff0', sun: '#ffdddd', snow: true,  roof: '#8a5a3a', wall: '#f2ede4' },
                { name: 'Весна', sky1: '#9fd8f0', sky2: '#eafcff', ground: '#7ec26a', ground2: '#59a04b', sun: '#ffe28a', snow: false, roof: '#8a5a3a', wall: '#f7f0dd' },
                { name: 'Лето',  sky1: '#5fc3ee', sky2: '#d8f6ff', ground: '#4fae3e', ground2: '#3d8a30', sun: '#ffd24a', snow: false, roof: '#8a5a3a', wall: '#faf3df' },
                { name: 'Осень', sky1: '#f0b46a', sky2: '#fcecd0', ground: '#b08848', ground2: '#8a6432', sun: '#ffbb55', snow: false, roof: '#7a4a2a', wall: '#f2e4c8' },
                { name: 'Зима',  sky1: '#8aa8cc', sky2: '#ddeaff', ground: '#e8f1fa', ground2: '#c6d8ec', sun: '#ffdddd', snow: true,  roof: '#8a5a3a', wall: '#f2ede4' }
            ];

            var season = SEASONS[1];
            var money, level, killed, quota, spawned, spawnTimer;
            var sats, bombs, shells, fx, houses, builders, soldiers, clouds, flakes;
            var state = 'ready', introTimer, endTimer, frame = 0;
            var running = false, raf = null, bound = false;

            var selUnit = null;                 /* выбранный мышкой персонаж */
            var keys = { left: false, right: false };

            var btnStart, btnBuilder, btnSoldier, btnRepair;

            /* ---------- звук (Web Audio) ---------- */
            var audioCtx = null;
            function ac() {
                if (!audioCtx) {
                    var C = window.AudioContext || window.webkitAudioContext;
                    if (C) audioCtx = new C();
                }
                return audioCtx;
            }
            function tone(freq, dur, type, vol, slideTo) {
                var a = ac(); if (!a) return;
                try {
                    var o = a.createOscillator(), g = a.createGain();
                    o.type = type || 'square';
                    o.frequency.setValueAtTime(freq, a.currentTime);
                    if (slideTo) o.frequency.exponentialRampToValueAtTime(slideTo, a.currentTime + dur);
                    g.gain.setValueAtTime(vol || 0.12, a.currentTime);
                    g.gain.exponentialRampToValueAtTime(0.001, a.currentTime + dur);
                    o.connect(g); g.connect(a.destination);
                    o.start(); o.stop(a.currentTime + dur);
                } catch (e) {}
            }
            function noiseBurst(dur, vol) {
                var a = ac(); if (!a) return;
                try {
                    var len = Math.floor(a.sampleRate * dur);
                    var buf = a.createBuffer(1, len, a.sampleRate);
                    var d = buf.getChannelData(0);
                    for (var i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * (1 - i / len);
                    var src = a.createBufferSource(); src.buffer = buf;
                    var g = a.createGain(); g.gain.value = vol || 0.25;
                    src.connect(g); g.connect(a.destination); src.start();
                } catch (e) {}
            }
            function sndShot()    { noiseBurst(0.06, 0.12); tone(170, 0.07, 'square', 0.07); }
            function sndBoom()    { noiseBurst(0.4, 0.3); tone(70, 0.35, 'sine', 0.18, 35); }
            function sndKill()    { tone(520, 0.45, 'sawtooth', 0.1, 70); }
            function sndSatDown() { noiseBurst(0.3, 0.25); tone(130, 0.3, 'sine', 0.12, 45); }
            function sndMoney()   { tone(880, 0.09, 'sine', 0.1);
                                    setTimeout(function () { tone(1320, 0.12, 'sine', 0.1); }, 70); }
            function sndFanfare() {
                var notes = [523, 659, 784, 1047, 784, 1047, 1319, 1568];
                for (var i = 0; i < notes.length; i++) {
                    (function (f, t) { setTimeout(function () { tone(f, 0.32, 'triangle', 0.16); }, t); })(notes[i], i * 260);
                }
            }

            /* ---------- состояние ---------- */
            function pickTarget() {
                var alive = [];
                for (var i = 0; i < houses.length; i++) if (houses[i].hp > 0) alive.push(i);
                return alive.length ? alive[Math.floor(Math.random() * alive.length)] : 0;
            }

            function newGame() {
                money = 100; level = 1; frame = 0;
                sats = []; bombs = []; shells = []; fx = []; flakes = []; clouds = [];
                for (var i = 0; i < 4; i++) clouds.push({ x: Math.random() * W, y: 30 + Math.random() * 60, s: 0.15 + Math.random() * 0.3 });
                houses = [];
                for (var j = 0; j < 5; j++) houses.push({ x: 30 + j * 120, hp: 3, people: 2 + (j % 2), people0: 2 + (j % 2), job: false });
                builders = []; soldiers = [];
                builders.push({ x: houses[0].x + HOUSE_W / 2, target: -1, prog: 0, busy: false, isSoldier: false });
                soldiers.push({ x: houses[1].x + HOUSE_W / 2, cool: 0, isSoldier: true });
                selUnit = null;
                keys.left = false; keys.right = false;
                setState('intro');
            }

            function setState(st) {
                state = st;
                if (st === 'intro') {
                    introTimer = 140;
                    quota = level * 10;
                    killed = 0; spawned = 0; spawnTimer = 70;
                    season = SEASONS[level - 1];
                    sats = []; bombs = []; shells = [];
                }
                if (st === 'lose') { endTimer = 260; }
                if (st === 'win')  { endTimer = 3600; sndFanfare(); }
                updateButtons();
            }

            function updateButtons() {
                var on = running && state === 'play';
                if (btnBuilder) btnBuilder.disabled = !on || money < 5;
                if (btnSoldier) btnSoldier.disabled = !on || money < 10;
                if (btnRepair)  btnRepair.disabled  = !on || money < 20;
            }

            /* ---------- выбор персонажа и найм мышкой ---------- */
            function hireBuilder() {
                if (state !== 'play' || money < 5) return;
                money -= 5;
                var idx = Math.floor(Math.random() * houses.length);
                var u = { x: houses[idx].x + HOUSE_W / 2, target: -1, prog: 0, busy: false, isSoldier: false };
                builders.push(u);
                selUnit = u;
                sndMoney();
            }

            function hireSoldier() {
                if (state !== 'play' || money < 10) return;
                money -= 10;
                var idx = Math.floor(Math.random() * houses.length);
                var u = { x: houses[idx].x + HOUSE_W / 2, cool: 0, isSoldier: true };
                soldiers.push(u);
                selUnit = u;
                sndMoney();
            }

            function hireRepair() {
                if (state !== 'play' || money < 20) return;
                var best = -1;
                for (var i = 0; i < houses.length; i++)
                    if (!houses[i].job && houses[i].hp < 3 && (best < 0 || houses[i].hp < houses[best].hp)) best = i;
                if (best < 0) return;
                var free = null;
                for (var b = 0; b < builders.length; b++) if (!builders[b].busy) { free = builders[b]; break; }
                if (!free) return;
                money -= 20;
                houses[best].job = true;
                free.busy = true; free.target = best; free.prog = 0;
                sndMoney();
            }

            function canvasClick(e) {
                if (state !== 'play') return;
                var rect = canvas.getBoundingClientRect();
                var mx = (e.clientX - rect.left) * (W / rect.width);
                var my = (e.clientY - rect.top) * (H / rect.height);

                var best = null, bd = 34;
                var check = function (arr) {
                    for (var i = 0; i < arr.length; i++) {
                        var dx = Math.abs(arr[i].x - mx);
                        var dy = Math.abs((GROUND_Y - 16) - my);
                        if (dx < bd && dy < 50) { bd = dx; best = arr[i]; }
                    }
                };
                check(soldiers); check(builders);
                if (best) selUnit = best;
            }

            /* ---------- клавиатура: стрелки + пробел ---------- */
            function onKeyDown(e) {
                if (!running) return;
                if (e.key === 'ArrowLeft')  { keys.left = true;  if (state === 'play') e.preventDefault(); }
                else if (e.key === 'ArrowRight') { keys.right = true; if (state === 'play') e.preventDefault(); }
                else if (e.key === ' ' || e.key === 'Spacebar') {
                    if (state === 'play') {
                        e.preventDefault();
                        tryFire();
                    }
                }
            }
            function onKeyUp(e) {
                if (e.key === 'ArrowLeft')  keys.left = false;
                if (e.key === 'ArrowRight') keys.right = false;
            }

            /* ---------- пробел: выстрел или ремонт ---------- */
            function tryFire() {
                if (state !== 'play' || !selUnit) return;
                if (selUnit.busy) return;               /* строитель занят ремонтом */

                if (selUnit.isSoldier) {
                    if (selUnit.cool > 0) return;
                    var best = null, bd = 1e9;
                    for (var i = 0; i < sats.length; i++) {
                        var d = Math.abs(sats[i].x - selUnit.x);
                        if (d < bd) { bd = d; best = sats[i]; }
                    }
                    if (!best) { tone(200, 0.05, 'square', 0.04); return; }
                    shells.push({ x: selUnit.x, y: GROUND_Y - 42, tx: best, life: 200 });
                    selUnit.cool = 16;
                    sndShot();
                } else {
                    var hb = -1, hbd = 60;
                    for (var h = 0; h < houses.length; h++) {
                        if (houses[h].hp <= 0 || houses[h].hp >= 3 || houses[h].job) continue;
                        var dd = Math.abs(selUnit.x - (houses[h].x + HOUSE_W / 2));
                        if (dd < hbd) { hbd = dd; hb = h; }
                    }
                    if (hb < 0) { tone(180, 0.08, 'square', 0.05); return; }
                    houses[hb].job = true;
                    selUnit.busy = true; selUnit.target = hb; selUnit.prog = 0;
                    noiseBurst(0.08, 0.08);
                }
            }

            /* ---------- мобильные кнопки ---------- */
            function cycleUnit() {
                if (state !== 'play') return;
                var all = soldiers.concat(builders);
                if (!all.length) return;
                var idx = all.indexOf(selUnit);
                selUnit = all[(idx + 1) % all.length];
            }
            function bindDefMobile() {
                var hold = function (btn, side) {
                    if (!btn) return;
                    btn.addEventListener('pointerdown', function (e) {
                        e.preventDefault();
                        ac();
                        keys[side] = true;
                    });
                    ['pointerup', 'pointercancel', 'pointerleave'].forEach(function (ev) {
                        btn.addEventListener(ev, function () { keys[side] = false; });
                    });
                };
                hold(document.getElementById('defMvLeft'), 'left');
                hold(document.getElementById('defMvRight'), 'right');
                var bF = document.getElementById('defMvFire');
                if (bF) bF.addEventListener('pointerdown', function (e) {
                    e.preventDefault();
                    ac();
                    tryFire();
                });
                var bC = document.getElementById('defMvChar');
                if (bC) bC.addEventListener('pointerdown', function (e) {
                    e.preventDefault();
                    ac();
                    cycleUnit();
                });
            }

            function bind() {
                if (bound) return;
                bound = true;
                btnStart   = document.getElementById('defendStart');
                btnBuilder = document.getElementById('defendBuilder');
                btnSoldier = document.getElementById('defendSoldier');
                btnRepair  = document.getElementById('defendRepair');

                btnStart.onclick   = function () { ac(); newGame(); startLoop(); };
                btnBuilder.onclick = hireBuilder;
                btnSoldier.onclick = hireSoldier;
                btnRepair.onclick  = hireRepair;

                canvas.addEventListener('click', canvasClick);
                window.addEventListener('keydown', onKeyDown);
                window.addEventListener('keyup', onKeyUp);
                bindDefMobile();
            }

            function explode(x, y, color) {
                for (var i = 0; i < 22; i++) {
                    var a = Math.random() * Math.PI * 2, sp = 1 + Math.random() * 3.2;
                    fx.push({ x: x, y: y, vx: Math.cos(a) * sp, vy: Math.sin(a) * sp - 1,
                              life: 25 + Math.random() * 20, c: color, r: 2 + Math.random() * 2.5 });
                }
            }

            function killUnitsNear(bx) {
                var radius = 30, died = false, k;
                for (var i = builders.length - 1; i >= 0; i--) {
                    var bd = builders[i];
                    if (Math.abs(bd.x - bx) < radius) {
                        if (bd.busy && bd.target >= 0 && houses[bd.target]) houses[bd.target].job = false;
                        if (selUnit === bd) selUnit = null;
                        for (k = 0; k < 6; k++)
                            fx.push({ x: bd.x, y: GROUND_Y - 18, vx: (Math.random() - 0.5) * 4, vy: -Math.random() * 3 - 1,
                                      life: 40, c: '#c0392b', r: 3 });
                        builders.splice(i, 1);
                        died = true;
                    }
                }
                for (var j = soldiers.length - 1; j >= 0; j--) {
                    var sd = soldiers[j];
                    if (Math.abs(sd.x - bx) < radius) {
                        if (selUnit === sd) selUnit = null;
                        for (k = 0; k < 6; k++)
                            fx.push({ x: sd.x, y: GROUND_Y - 18, vx: (Math.random() - 0.5) * 4, vy: -Math.random() * 3 - 1,
                                      life: 40, c: '#c0392b', r: 3 });
                        soldiers.splice(j, 1);
                        died = true;
                    }
                }
                if (died) sndKill();
            }

            function hitHouse(idx) {
                var h = houses[idx];
                if (h.hp <= 0) return;
                h.hp--;
                if (h.hp === 0) {
                    h.people = 0;
                    sndBoom(); sndKill();
                    for (var k = 0; k < 6; k++)
                        fx.push({ x: h.x + HOUSE_W / 2, y: GROUND_Y - 30,
                                  vx: (Math.random() - 0.5) * 4, vy: -Math.random() * 3 - 1,
                                  life: 45, c: '#c0392b', r: 3 });
                } else {
                    sndBoom();
                }
                var alive = false;
                for (var i = 0; i < houses.length; i++) if (houses[i].hp > 0) { alive = true; break; }
                if (!alive) setState('lose');
            }

            function update() {
                frame++;
                clouds.forEach(function (c) { c.x += c.s; if (c.x > W + 80) c.x = -90; });

                if (season.snow) {
                    if (frame % 3 === 0) flakes.push({ x: Math.random() * W, y: -4, v: 0.4 + Math.random() * 0.8, d: Math.random() * 6 });
                    for (var f = flakes.length - 1; f >= 0; f--) {
                        flakes[f].y += flakes[f].v;
                        flakes[f].x += Math.sin((flakes[f].y + flakes[f].d * 30) / 28) * 0.35;
                        if (flakes[f].y > H) flakes.splice(f, 1);
                    }
                }

                for (var p = fx.length - 1; p >= 0; p--) {
                    var q = fx[p];
                    q.x += q.vx; q.y += q.vy; q.vy += 0.06; q.life--;
                    if (q.life <= 0) fx.splice(p, 1);
                }

                if (state === 'intro') {
                    if (--introTimer <= 0) { state = 'play'; updateButtons(); }
                    return;
                }

                if (state === 'lose') {
                    if (--endTimer <= 0) newGame();
                    return;
                }

                if (state === 'win') {
                    if (frame % 30 === 0) {
                        var wx = 80 + Math.random() * (W - 160), wy = 60 + Math.random() * 120;
                        var cols = ['#ff5252', '#ffd740', '#69f0ae', '#40c4ff', '#e040fb', '#ffffff'];
                        var c0 = cols[Math.floor(Math.random() * cols.length)];
                        for (var n = 0; n < 36; n++) {
                            var ang = (n / 36) * Math.PI * 2, sp2 = 1.2 + Math.random() * 1.6;
                            fx.push({ x: wx, y: wy, vx: Math.cos(ang) * sp2, vy: Math.sin(ang) * sp2,
                                      life: 60 + Math.random() * 30, c: c0, r: 2.5 });
                        }
                        tone(600 + Math.random() * 500, 0.15, 'sine', 0.06);
                    }
                    return;
                }

                /* ---------- движение активного персонажа стрелками ---------- */
                if (selUnit && !selUnit.busy) {
                    var spd = 2.4;
                    if (keys.left)  selUnit.x -= spd;
                    if (keys.right) selUnit.x += spd;
                    if (selUnit.x < 12) selUnit.x = 12;
                    if (selUnit.x > W - 12) selUnit.x = W - 12;
                }
                for (var sc = 0; sc < soldiers.length; sc++) if (soldiers[sc].cool > 0) soldiers[sc].cool--;

                /* ---------- спутники ---------- */
                if (spawned < quota && --spawnTimer <= 0) {
                    sats.push({
                        x: Math.random() < 0.5 ? -40 : W + 40,
                        y: 45 + Math.random() * 60,
                        vx: (Math.random() < 0.5 ? -1 : 1) * (1.8 + Math.random() * 1.2 + level * 0.16),
                        hp: 2, dead: false, t: Math.random() * 100,
                        target: pickTarget(), dropped: false
                    });
                    spawned++;
                    spawnTimer = Math.max(70, 200 - level * 20);
                }

                for (var i = sats.length - 1; i >= 0; i--) {
                    var s = sats[i];
                    s.x += s.vx; s.t += 0.05;
                    s.y += Math.sin(s.t) * 0.25;
                    if (s.x < -50) { s.x = -50; s.vx = Math.abs(s.vx); }
                    if (s.x > W + 50) { s.x = W + 50; s.vx = -Math.abs(s.vx); }
                    if (!s.dropped) {
                        var h = houses[s.target];
                        if (h.hp <= 0) s.target = pickTarget();
                        else if (Math.abs(s.x - (h.x + HOUSE_W / 2)) < 26) {
                            s.dropped = true;
                            bombs.push({ x: s.x, y: s.y + 12, vx: s.vx * 0.4, vy: 2 + level * 0.25, t: s.target });
                        }
                    }
                }

                /* ---------- бомбы ---------- */
                for (var b = bombs.length - 1; b >= 0; b--) {
                    var bo = bombs[b];
                    bo.x += bo.vx; bo.y += bo.vy; bo.vy += 0.03;
                    var hh = houses[bo.t];
                    if (hh && bo.x > hh.x - 5 && bo.x < hh.x + HOUSE_W + 5 && bo.y >= GROUND_Y - HOUSE_H) {
                        bombs.splice(b, 1);
                        hitHouse(bo.t);
                        explode(bo.x, bo.y, '#ff9a3c');
                        killUnitsNear(bo.x);
                    } else if (bo.y > H - 10) {
                        bombs.splice(b, 1);
                        explode(bo.x, GROUND_Y, '#ff9a3c');
                        killUnitsNear(bo.x);
                    }
                }

                /* ---------- снаряды (выпущенные по пробелу) ---------- */
                for (var sh = shells.length - 1; sh >= 0; sh--) {
                    var el = shells[sh];
                    var dx = el.tx.x - el.x, dy = el.tx.y - el.y;
                    var dist = Math.sqrt(dx * dx + dy * dy) || 1;
                    el.x += dx / dist * 8; el.y += dy / dist * 8;
                    el.life--;
                    if (dist < 10) {
                        shells.splice(sh, 1);
                        if (!el.tx.dead) {
                            el.tx.hp--;
                            if (el.tx.hp <= 0) {
                                el.tx.dead = true;
                                killed++;
                                var ix = sats.indexOf(el.tx);
                                if (ix >= 0) sats.splice(ix, 1);
                                explode(el.tx.x, el.tx.y, '#7fd4ff');
                                sndSatDown();
                                if (killed >= quota) {
                                    if (level >= 5) setState('win');
                                    else { level++; setState('intro'); }
                                }
                            }
                        }
                    } else if (el.life <= 0) shells.splice(sh, 1);
                }

                /* ---------- строители (ремонт) ---------- */
                for (var bi = 0; bi < builders.length; bi++) {
                    var bd2 = builders[bi];
                    if (!bd2.busy) continue;
                    var th = houses[bd2.target];
                    if (!th || th.hp >= 3) {
                        if (th) th.job = false;
                        bd2.busy = false; bd2.prog = 0; bd2.target = -1;
                        continue;
                    }
                    bd2.prog++;
                    if (bd2.prog % 14 === 0) noiseBurst(0.05, 0.06);
                    if (bd2.prog > 140) {
                        th.hp = 3; th.job = false;
                        th.people = th.people0;
                        money += 10;
                        sndMoney();
                        explode(th.x + HOUSE_W / 2, GROUND_Y - HOUSE_H / 2, '#ffe680');
                        bd2.busy = false; bd2.prog = 0; bd2.target = -1;
                    }
                }

                updateButtons();
            }

            /* ---------- отрисовка ---------- */
            function drawGuy(x, y, color, helmet, selected) {
                ctx.strokeStyle = '#2a2a2a'; ctx.lineWidth = 2;
                ctx.beginPath();
                ctx.moveTo(x - 3, y); ctx.lineTo(x - 3, y - 10);
                ctx.moveTo(x + 3, y); ctx.lineTo(x + 3, y - 10);
                ctx.stroke();
                ctx.fillStyle = color;
                ctx.fillRect(x - 5, y - 22, 10, 12);
                ctx.fillStyle = '#e8b088';
                ctx.beginPath(); ctx.arc(x, y - 26, 5, 0, Math.PI * 2); ctx.fill();
                if (helmet) {
                    ctx.fillStyle = helmet;
                    ctx.beginPath(); ctx.arc(x, y - 27, 5.5, Math.PI, 0); ctx.fill();
                }
                if (selected) {
                    var bob = Math.sin(frame / 8) * 3;
                    ctx.fillStyle = '#ffd400';
                    ctx.beginPath();
                    ctx.moveTo(x, y - 44 + bob);
                    ctx.lineTo(x - 6, y - 53 + bob);
                    ctx.lineTo(x + 6, y - 53 + bob);
                    ctx.closePath(); ctx.fill();
                }
            }

            function drawTree(x, baseY) {
                ctx.fillStyle = '#5a3a1a';
                ctx.fillRect(x - 3, baseY - 16, 6, 16);
                ctx.fillStyle = season.snow ? '#2f5a4f' : '#2e7d32';
                ctx.beginPath();
                ctx.moveTo(x, baseY - 52); ctx.lineTo(x + 16, baseY - 16); ctx.lineTo(x - 16, baseY - 16);
                ctx.closePath(); ctx.fill();
                if (season.snow) {
                    ctx.fillStyle = 'rgba(255,255,255,0.75)';
                    ctx.beginPath();
                    ctx.moveTo(x, baseY - 52); ctx.lineTo(x + 8, baseY - 36); ctx.lineTo(x - 8, baseY - 36);
                    ctx.closePath(); ctx.fill();
                }
            }

            function drawHouse(h) {
                var x = h.x, top = GROUND_Y - HOUSE_H;
                if (h.hp <= 0) {
                    ctx.fillStyle = '#7a7a72';
                    ctx.fillRect(x + 6, GROUND_Y - 26, HOUSE_W - 12, 26);
                    ctx.fillStyle = '#5a5a52';
                    ctx.fillRect(x + 14, GROUND_Y - 38, 20, 14);
                    ctx.fillRect(x + 44, GROUND_Y - 30, 16, 10);
                    return;
                }
                ctx.fillStyle = h.hp === 1 ? '#d8c8b0' : season.wall;
                ctx.fillRect(x, top, HOUSE_W, HOUSE_H);
                ctx.fillStyle = h.hp === 1 ? '#9a7a5a' : season.roof;
                ctx.beginPath();
                ctx.moveTo(x - 8, top); ctx.lineTo(x + HOUSE_W / 2, top - 24); ctx.lineTo(x + HOUSE_W + 8, top);
                ctx.closePath(); ctx.fill();
                ctx.fillStyle = '#6a4a2a';
                ctx.fillRect(x + HOUSE_W / 2 - 9, GROUND_Y - 26, 18, 26);
                ctx.fillStyle = h.hp === 2 ? '#ffe9a8' : '#9fc8e8';
                ctx.fillRect(x + 10, top + 12, 16, 14);
                ctx.fillRect(x + HOUSE_W - 26, top + 12, 16, 14);
                ctx.strokeStyle = '#8a6a4a'; ctx.lineWidth = 2;
                if (h.hp === 1) { ctx.beginPath(); ctx.moveTo(x + 20, top + 8); ctx.lineTo(x + 30, GROUND_Y - 30); ctx.stroke(); }
                if (h.hp === 2) { ctx.beginPath(); ctx.moveTo(x + HOUSE_W - 18, top + 4); ctx.lineTo(x + HOUSE_W - 26, GROUND_Y - 34); ctx.stroke(); }
                for (var k = 0; k < h.people; k++) drawGuy(x + 14 + k * 22, GROUND_Y, '#3a5a8a');
            }

            function drawSat(s) {
                ctx.fillStyle = '#2b6cb0';
                ctx.fillRect(s.x - 30, s.y - 4, 22, 8);
                ctx.fillRect(s.x + 8, s.y - 4, 22, 8);
                ctx.fillStyle = '#c8ccd4';
                ctx.fillRect(s.x - 9, s.y - 8, 18, 16);
                ctx.fillStyle = '#8892a0';
                ctx.fillRect(s.x - 9, s.y - 8, 18, 5);
                if (Math.floor(frame / 10) % 2 === 0) {
                    ctx.fillStyle = '#ff4040';
                    ctx.beginPath(); ctx.arc(s.x, s.y - 10, 2.5, 0, Math.PI * 2); ctx.fill();
                }
                if (s.hp === 1) {
                    ctx.strokeStyle = '#ff6666'; ctx.lineWidth = 2;
                    ctx.strokeRect(s.x - 9, s.y - 8, 18, 16);
                }
            }

            function hud() {
                ctx.fillStyle = 'rgba(255,255,255,0.88)';
                ctx.fillRect(8, 8, 168, 26);
                ctx.fillRect(W - 198, 8, 190, 26);
                ctx.fillRect(W - 198, 40, 190, 24);
                ctx.textAlign = 'left';
                ctx.font = 'bold 15px Tahoma, sans-serif';
                ctx.fillStyle = '#1f6b32';
                ctx.fillText('Деньги: ' + money + ' \u20BD', 18, 26);
                ctx.fillStyle = '#2b4d7a';
                ctx.textAlign = 'right';
                ctx.fillText('Сбито: ' + killed + ' из ' + quota, W - 16, 26);
                ctx.font = '13px Tahoma, sans-serif';
                ctx.fillText('Уровень ' + level + '/5 \u00B7 ' + season.name, W - 16, 57);
                ctx.textAlign = 'left';
            }

            function panel(t1, t2, t3) {
                ctx.fillStyle = 'rgba(20,40,70,0.65)';
                ctx.fillRect(0, 0, W, H);
                ctx.textAlign = 'center';
                ctx.fillStyle = '#fff';
                ctx.font = 'bold 34px Tahoma, sans-serif';
                ctx.fillText(t1, W / 2, 150);
                ctx.font = '16px Tahoma, sans-serif';
                ctx.fillText(t2, W / 2, 190);
                ctx.fillText(t3, W / 2, 218);
                ctx.fillStyle = '#ffe28a';
                ctx.fillText('Мышкой — выбор персонажа \u00B7 Стрелки — движение \u00B7 Пробел — выстрел/ремонт', W / 2, 258);
                ctx.textAlign = 'left';
            }

            function overlayText(txt, color, size, dy) {
                ctx.textAlign = 'center';
                ctx.font = 'bold ' + size + 'px Tahoma, sans-serif';
                ctx.shadowColor = 'rgba(0,0,0,0.8)'; ctx.shadowBlur = 10;
                ctx.fillStyle = color;
                ctx.fillText(txt, W / 2, 170 + (dy || 0));
                ctx.shadowBlur = 0;
                ctx.textAlign = 'left';
            }

            function winnerText(txt, y) {
                var gr2 = ctx.createLinearGradient(W / 2 - 160, 0, W / 2 + 160, 0);
                gr2.addColorStop(0, '#ff4040'); gr2.addColorStop(0.25, '#ffb300');
                gr2.addColorStop(0.5, '#ffe680'); gr2.addColorStop(0.75, '#69f0ae'); gr2.addColorStop(1, '#40c4ff');
                ctx.textAlign = 'center';
                ctx.font = '900 64px "Arial Black", Impact, sans-serif';
                ctx.shadowColor = 'rgba(255,120,0,0.8)'; ctx.shadowBlur = 24;
                ctx.fillStyle = gr2;
                ctx.fillText(txt, W / 2, y);
                ctx.shadowBlur = 0;
                ctx.textAlign = 'left';
            }

            function draw() {
                var s = season;
                var gr = ctx.createLinearGradient(0, 0, 0, GROUND_Y);
                gr.addColorStop(0, s.sky1); gr.addColorStop(1, s.sky2);
                ctx.fillStyle = gr; ctx.fillRect(0, 0, W, GROUND_Y);

                ctx.beginPath(); ctx.arc(64, 52, 22, 0, Math.PI * 2);
                ctx.fillStyle = s.sun; ctx.fill();

                ctx.fillStyle = 'rgba(255,255,255,0.85)';
                for (var c = 0; c < clouds.length; c++) {
                    var cl = clouds[c];
                    ctx.beginPath();
                    ctx.arc(cl.x, cl.y, 14, 0, Math.PI * 2);
                    ctx.arc(cl.x + 17, cl.y + 4, 11, 0, Math.PI * 2);
                    ctx.arc(cl.x - 17, cl.y + 5, 10, 0, Math.PI * 2);
                    ctx.fill();
                }

                if (s.snow) {
                    ctx.fillStyle = 'rgba(255,255,255,0.9)';
                    for (var f = 0; f < flakes.length; f++) {
                        ctx.beginPath(); ctx.arc(flakes[f].x, flakes[f].y, 2, 0, Math.PI * 2); ctx.fill();
                    }
                }

                ctx.fillStyle = s.ground2; ctx.fillRect(0, GROUND_Y, W, H - GROUND_Y);
                ctx.fillStyle = s.ground;  ctx.fillRect(0, GROUND_Y, W, 10);

                if (!houses) {
                    panel('Спаси дома!', 'Соберите строителей и военных, защитите 5 домов от спутников.', 'Нажмите «Начать игру»');
                    return;
                }

                drawTree(180, GROUND_Y); drawTree(560, GROUND_Y);

                for (var i = 0; i < houses.length; i++) drawHouse(houses[i]);

                for (var b2 = 0; b2 < builders.length; b2++) {
                    var bd = builders[b2];
                    drawGuy(bd.x, GROUND_Y, '#e8b400', bd.busy ? '#ffd24a' : null, selUnit === bd);
                }
                for (var so = 0; so < soldiers.length; so++) {
                    var sol = soldiers[so];
                    drawGuy(sol.x, GROUND_Y, '#4a7a3a', '#3a5a2a', selUnit === sol);
                    ctx.strokeStyle = '#222'; ctx.lineWidth = 2;
                    ctx.beginPath(); ctx.moveTo(sol.x + 6, GROUND_Y - 20); ctx.lineTo(sol.x + 10, GROUND_Y - 46); ctx.stroke();
                }

                for (var si = 0; si < sats.length; si++) drawSat(sats[si]);

                for (var b3 = 0; b3 < bombs.length; b3++) {
                    var bo2 = bombs[b3];
                    ctx.fillStyle = '#333a44';
                    ctx.beginPath();
                    if (ctx.ellipse) {
                        ctx.ellipse(bo2.x, bo2.y, 6, 9, Math.atan2(bo2.vy, bo2.vx), 0, Math.PI * 2);
                    } else {
                        ctx.arc(bo2.x, bo2.y, 6, 0, Math.PI * 2);
                    }
                    ctx.fill();
                    ctx.strokeStyle = '#666'; ctx.lineWidth = 2;
                    ctx.beginPath(); ctx.moveTo(bo2.x, bo2.y); ctx.lineTo(bo2.x - bo2.vx * 4, bo2.y - bo2.vy * 4); ctx.stroke();
                }

                ctx.fillStyle = '#ffdd44';
                for (var sh2 = 0; sh2 < shells.length; sh2++) {
                    ctx.beginPath(); ctx.arc(shells[sh2].x, shells[sh2].y, 3, 0, Math.PI * 2); ctx.fill();
                }

                for (var p2 = 0; p2 < fx.length; p2++) {
                    var q2 = fx[p2];
                    ctx.globalAlpha = Math.min(1, q2.life / 20);
                    ctx.fillStyle = q2.c;
                    ctx.beginPath(); ctx.arc(q2.x, q2.y, q2.r, 0, Math.PI * 2); ctx.fill();
                }
                ctx.globalAlpha = 1;

                if (state !== 'ready') hud();

                if (state === 'ready') {
                    panel('Спаси дома!', 'Соберите строителей и военных, защитите 5 домов от спутников.', 'Нажмите «Начать игру»');
                }
                if (state === 'intro') {
                    panel('Уровень ' + level + ' из 5',
                          'Нужно сбить ' + quota + ' спутников',
                          'Сезон: ' + s.name);
                }
                if (state === 'play' && !selUnit) {
                    ctx.textAlign = 'center';
                    ctx.font = 'italic 15px Tahoma, sans-serif';
                    ctx.fillStyle = 'rgba(30,50,80,0.85)';
                    ctx.fillText('Кликните мышкой по военному или строителю, чтобы им управлять', W / 2, H - 14);
                    ctx.textAlign = 'left';
                }
                if (state === 'lose') {
                    overlayText('GAME OVER', '#ff3b30', 64);
                    overlayText('Игра начинается заново...', '#ffffff', 22, 38);
                }
                if (state === 'win') {
                    winnerText('WINNER!', 96);
                    overlayText('Все спутники сбиты — дома спасены!', '#ffffff', 22, 36);
                }
            }

            /* ---------- цикл и переключение ---------- */
            function loop() {
                if (!running) return;
                update();
                draw();
                raf = requestAnimationFrame(loop);
            }
            function startLoop() {
                if (running) return;
                running = true;
                raf = requestAnimationFrame(loop);
            }
            function stopAll() {
                running = false;
                if (raf) { cancelAnimationFrame(raf); raf = null; }
                state = 'ready';
                selUnit = null;
                keys.left = false; keys.right = false;
                updateButtons();
                draw();
            }
            function start() {
                bind();
                if (!running) draw();
            }
            return { start: start, stop: stopAll };
        })();


        /* ==================================================
           НАСЛЕДИЕ — экономическая стратегия
           ================================================== */
        var Heritage = (function () {
            /* ---------- КОНСТАНТЫ (можно менять) ---------- */
            var CFG = {
                START_MONEY: 3000000,   // наследство
                FOOD_PRICE: 60000,      // цена покупки еды за один платёж (у пользователя была 10 000)
                UTIL_PRICE: 10000,      // коммунальный платёж (в задании 50 000 — поставьте здесь 50000)
                FINE: 100,              // штраф за неуплату ЖКХ
                HOUSE_PRICE: 1500000,   // цена дома (в задании 10 000 000 — поставьте здесь 10000000)
                HOUSES_NEEDED: 2,
                HOUSE1_DUE: 10,         // первый дом нужен к концу 1-го года (10-я минута)
                HOUSE2_DUE: 60,         // второй дом нужен с 51-й минуты
                GAME_MINUTES: 100,
                YEAR_MINUTES: 10,
                POP_START: 5,
                POP_LATE: 10,
                POP_LATE_AT: 51,
                REST_PRICE: 50000, REST_EVERY_MIN: 10,
                CLOTH_PRICE: 10000, CLOTH_EVERY_MIN: 2.5,
                MED_PRICE: 10000, MED_EVERY_MIN: 5,
                TAX_RATE: 0.13,
                FOOD_EVERY_SEC: 20,   // еда — каждые 20 секунд (реальное время)
                UTIL_EVERY_SEC: 80,   // ЖКХ — каждые 80 секунд (реальное время)
                SECTOR_MAX: 1000,
                SECTOR_START: [100, 200, 300],
                COOKIE: "heritageSave"
            };
            var SECTOR_NAMES = ["Электроэнергетика", "Строительство", "Ритейл"];
            var SECTOR_COLORS = ["#1a6fdb", "#d97706", "#2e8b57"];
            var SEASONS = [
                { name: "Весна", cls: "her-spring", tint: "rgba(120,220,140,0.10)", g1: "#f2fbee", g2: "#dcf3e0" },
                { name: "Лето", cls: "her-summer", tint: "rgba(255,210,90,0.12)", g1: "#fdf7e3", g2: "#fdecc2" },
                { name: "Осень", cls: "her-autumn", tint: "rgba(200,140,70,0.12)", g1: "#fbf3e6", g2: "#f3e2cc" },
                { name: "Зима", cls: "her-winter", tint: "rgba(150,190,235,0.15)", g1: "#f0f6fd", g2: "#dceafa" }
            ]

            var canvas = document.getElementById("herCanvas");
            if (!canvas) return { start: function () {}, stop: function () {} };
            var ctx = canvas.getContext("2d");
            var W = canvas.width, Hh = canvas.height;

            var logEl = document.getElementById("herLog");
            var S = null;            // состояние игры
            var timer = null;
            var running = false;
            var paused = false;
            var lastTick = 0;
            var musicOn = true;
            var musicTimer = null;

            function fmt(n) {
                n = Math.round(n);
                return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, " ");
            }
            function fmtTime(t) {
                var m = Math.floor(t), s = Math.floor((t - m) * 60);
                return m + ":" + (s < 10 ? "0" : "") + s;
            }
            function logClass(msg) {
                var m = String(msg).toLowerCase();
                if (m.indexOf("нет денег") >= 0 || m.indexOf("не хватает") >= 0 || m.indexOf("умер") >= 0 ||
                    m.indexOf("game over") >= 0 || m.indexOf("неуплата") >= 0 || m.indexOf("вовремя") >= 0 ||
                    m.indexOf("налог") >= 0) return "h-bad";
                if (m.indexOf("+") >= 0 || m.indexOf("пройдена") >= 0 || m.indexOf("выросло") >= 0 ||
                    m.indexOf("сохранён") >= 0) return "h-good";
                if (m.indexOf("не забудьте") >= 0 || m.indexOf("некорректн") >= 0) return "h-warn";
                if (m.indexOf("куплен") >= 0 || m.indexOf("оплач") >= 0 || m.indexOf("продано") >= 0 ||
                    m.indexOf("во вклад") >= 0 || m.indexOf("на копительный") >= 0 || m.indexOf("на накопительный") >= 0) return "h-act";
                return "";
            }
            function log(msg) {
                var div = document.createElement("div");
                div.textContent = "[" + fmtTime(S ? S.t : 0) + "] " + msg;
                div.className = logClass(msg);
                logEl.insertBefore(div, logEl.firstChild);
                while (logEl.childNodes.length > 60) logEl.removeChild(logEl.lastChild);
            }
            function logBottom(msg) {
                var div = document.createElement("div");
                div.textContent = msg;
                div.className = "h-sum";
                logEl.appendChild(div);
                while (logEl.childNodes.length > 80) logEl.removeChild(logEl.firstChild);
            }
            
function showExpenseSummary() {
                var tot100 = Math.round(S.spent || 0);
                var tot800 = tot100 * 8;
                log("Расходы за игру: еда ?" + fmt(S.spentFood || 0) + ", ЖКХ ?" + fmt(S.spentUtil || 0) +
                    ", штрафы ?" + fmt(S.spentFine || 0) + ", отдых ?" + fmt(S.spentRest || 0) +
                    ", одежда ?" + fmt(S.spentCloth || 0) + ", лекарства ?" + fmt(S.spentMed || 0) +
                    ", дома ?" + fmt(S.spentHouse || 0) + ".");
                logBottom("Общий расход за 100 минут: ?" + fmt(tot100) + " ?");
                logBottom("Пересчёт на 800 минут (при том же темпе): ?" + fmt(tot800) + " ?");
            }

            /* ---------- звук: спокойный эмбиент ---------- */
            function audioCtx() {
                if (!Heritage.ac) {
                    var C = window.AudioContext || window.webkitAudioContext;
                    if (C) Heritage.ac = new C();
                }
                if (Heritage.ac && Heritage.ac.state === "suspended") Heritage.ac.resume();
                return Heritage.ac;
            }
            function padNote(freq, t, dur, vol) {
                var a = audioCtx(); if (!a) return;
                var o = a.createOscillator(), g = a.createGain(), o2 = a.createOscillator(), g2 = a.createGain();
                o.type = "sine"; o2.type = "sine";
                o.frequency.setValueAtTime(freq, t);
                o2.frequency.setValueAtTime(freq * 1.005, t);
                g.gain.setValueAtTime(0.0001, t);
                g.gain.linearRampToValueAtTime(vol, t + dur * 0.35);
                g.gain.linearRampToValueAtTime(0.0001, t + dur);
                g2.gain.value = 0.5;
                o.connect(g); o2.connect(g2); g2.connect(g); g.connect(a.destination);
                o.start(t); o.stop(t + dur + 0.1);
                o2.start(t); o2.stop(t + dur + 0.1);
            }
            function startMusic() {
                if (musicTimer || !audioCtx()) return;
                var CHORDS = [
                    [220.0, 261.6, 329.6],   // A3 C4 E4
                    [174.6, 220.0, 261.6],   // F3 A3 C4
                    [196.0, 246.9, 329.6],   // G3 B3 E4
                    [261.6, 329.6, 392.0]    // C4 E4 G4
                ];
                var step = 0;
                var nextT = Heritage.ac.currentTime + 0.2;
                function sched() {
                    if (!Heritage.ac) return;
                    while (nextT < Heritage.ac.currentTime + 1.2) {
                        var ch = CHORDS[step % CHORDS.length];
                        for (var i = 0; i < ch.length; i++)
                            padNote(ch[i], nextT, 3.6, 0.018);
                        padNote(ch[0] / 2, nextT, 3.8, 0.022);
                        nextT += 3.8;
                        step++;
                    }
                }
                musicTimer = setInterval(sched, 600);
                sched();
            }
            function stopMusic() {
                if (musicTimer) { clearInterval(musicTimer); musicTimer = null; }
            }
            function blip(freq, dur, vol) {
                var a = audioCtx(); if (!a) return;
                var t = a.currentTime;
                var o = a.createOscillator(), g = a.createGain();
                o.type = "sine";
                o.frequency.setValueAtTime(freq, t);
                g.gain.setValueAtTime(vol || 0.06, t);
                g.gain.exponentialRampToValueAtTime(0.001, t + dur);
                o.connect(g); g.connect(a.destination);
                o.start(t); o.stop(t + dur);
            }

            /* ---------- состояние ---------- */
            function freshState() {
                return {
                    t: 0,
                    cash: CFG.START_MONEY,
                    dep: 0,        // банковский вклад
                    sav: 0,        // накопительный счёт
                    prices: CFG.SECTOR_START.slice(),
                    shares: [0, 0, 0],
                    tp: [null, null, null],
                    hist: [[], [], []],
                    stockCost: [0, 0, 0],
                    nextRest: 0, nextCloth: 0, nextMed: 0,
                    pop: CFG.POP_START,
                    houses: 0,
                    inflYear: 1,   // текущий год (1..10)
                    baseFood: CFG.FOOD_PRICE,
                    baseUtil: CFG.UTIL_PRICE,
                    baseHouse: CFG.HOUSE_PRICE,
                    baseRest: CFG.REST_PRICE,
                    baseCloth: CFG.CLOTH_PRICE,
                    baseMed: CFG.MED_PRICE,
                    nextFood: CFG.FOOD_EVERY_SEC / 60,
                    nextUtil: CFG.UTIL_EVERY_SEC / 60,
                    spent: 0, spentFood: 0, spentUtil: 0, spentRest: 0,
                    spentCloth: 0, spentMed: 0, spentHouse: 0, spentFine: 0,
                    over: 0,       // 0 играем, 1 победа, 2 гибель населения, 3 время вышло
                    popLate: false,
                    speed: 1
                };
            }
            function rateForYear(y) { return 0.06 + 0.02 * (y - 1); }
            function currentRate() { return rateForYear(S.inflYear); }

            // Цена растёт в 2 раза после удвоения населения (с 51-й минуты)
            function popMult() { return S.popLate ? 2 : 1; }
            function foodPrice() { return Math.round(S.baseFood * popMult()); }
            function restPrice() { return Math.round((S.baseRest || CFG.REST_PRICE) * popMult()); }
            function clothPrice() { return Math.round((S.baseCloth || CFG.CLOTH_PRICE) * popMult()); }
            function medPrice() { return Math.round((S.baseMed || CFG.MED_PRICE) * popMult()); }
            function utilPrice() { return Math.round(S.baseUtil * popMult()); }

            /* ---------- сохранение в куки ---------- */
            function saveState() {
                if (!S) return;
                var copy = JSON.parse(JSON.stringify(S));
                for (var i = 0; i < 3; i++) copy.hist[i] = copy.hist[i].slice(-60);
                try {
                    document.cookie = CFG.COOKIE + "=" + encodeURIComponent(JSON.stringify(copy)) +
                        "; path=/; max-age=" + (7 * 24 * 3600);
                } catch (e) {}
            }
            function loadState() {
                try {
                    var m = document.cookie.match(new RegExp("(?:^|; )" + CFG.COOKIE + "=([^;]*)"));
                    if (!m) return null;
                    var s = JSON.parse(decodeURIComponent(m[1]));
                    if (!s || typeof s.cash !== "number") return null;
                    return s;
                } catch (e) { return null; }
            }
            function clearCookie() {
                document.cookie = CFG.COOKIE + "=; path=/; max-age=0";
            }

            /* ---------- игровые события ---------- */
            function addSpent(kind, amount) {
                S.spent = (S.spent || 0) + amount;
                S["spent" + kind] = (S["spent" + kind] || 0) + amount;
            }
            function payFood() {
                var price = foodPrice();
                if (S.cash >= price) { S.cash -= price; addSpent("Food", price); log("Куплена еда: ?" + fmt(price) + " ?"); }
                else {
                    if (S.pop > 0) {
                        S.pop--;
                        log("Нет денег на еду! Умер житель. Население: " + S.pop);
                        blip(180, 0.3, 0.08);
                    }
                }
                S.nextFood = S.t + CFG.FOOD_EVERY_SEC / 60;
            }
            function payUtil() {
                var price = utilPrice();
                if (S.cash >= price) { S.cash -= price; addSpent("Util", price); log("ЖКХ оплачено: ?" + fmt(price) + " ?"); }
                else { S.cash -= CFG.FINE; addSpent("Fine", CFG.FINE); log("Неуплата ЖКХ — штраф ?" + fmt(CFG.FINE) + " ?"); }
                S.nextUtil = S.t + CFG.UTIL_EVERY_SEC / 60;
            }
            function payRest() {
                var price = restPrice();
                if (S.cash >= price) { S.cash -= price; addSpent("Rest", price); log("Отдых: ?" + fmt(price) + " ?"); }
                else log("Нет денег на отдых (" + fmt(price) + " ?) — пропущен");
                S.nextRest = S.t + CFG.REST_EVERY_MIN;
            }
            function payCloth() {
                var price = clothPrice();
                if (S.cash >= price) { S.cash -= price; addSpent("Cloth", price); log("Куплена одежда: ?" + fmt(price) + " ?"); }
                else log("Нет денег на одежду (" + fmt(price) + " ?) — пропущено");
                S.nextCloth = S.t + CFG.CLOTH_EVERY_MIN;
            }
            function payMed() {
                var price = medPrice();
                if (S.cash >= price) { S.cash -= price; addSpent("Med", price); log("Куплены лекарства: ?" + fmt(price) + " ?"); }
                else log("Нет денег на лекарства (" + fmt(price) + " ?) — пропущено");
                S.nextMed = S.t + CFG.MED_EVERY_MIN;
            }

            function checkHouses() {
                var needed = (S.t >= CFG.HOUSE1_DUE ? 1 : 0) + (S.t >= CFG.HOUSE2_DUE ? 1 : 0);
                if (S.houses < needed) {
                    log("Дом не куплен вовремя! Умер житель.");
                    S.pop--;
                    blip(160, 0.4, 0.09);
                }
            }
            function yearEnd() {
                var rate = currentRate();
                var depInt = Math.round(S.dep * rate);
                var savInt = Math.round(S.sav * rate);
                if (depInt > 0) log("Вклад: проценты +" + fmt(depInt) + " ? (" + Math.round(rate * 100) + "%)");
                if (savInt > 0) log("Накопительный счёт: +" + fmt(savInt) + " ?");
                S.cash += depInt + savInt;
                var depTax = depInt > 0 ? Math.round(depInt * CFG.TAX_RATE) : 0;
                var savTax = savInt > 0 ? Math.round(savInt * CFG.TAX_RATE) : 0;
                if (depTax > 0) { S.cash -= depTax; log("Налог 13% (проценты вклада): ?" + fmt(depTax) + " ?"); }
                if (savTax > 0) { S.cash -= savTax; log("Налог 13% (проценты накопительного счёта): ?" + fmt(savTax) + " ?"); }
                S.inflYear++;
                if (S.inflYear > 10) return;
                var r = rateForYear(S.inflYear);
                var k = 1 + r;
                S.baseFood = Math.round(S.baseFood * k);
                S.baseUtil = Math.round(S.baseUtil * k);
                S.baseHouse = Math.round(S.baseHouse * k);
                S.baseRest = Math.round((S.baseRest || CFG.REST_PRICE) * k);
                S.baseCloth = Math.round((S.baseCloth || CFG.CLOTH_PRICE) * k);
                S.baseMed = Math.round((S.baseMed || CFG.MED_PRICE) * k);
                log("Начался год " + S.inflYear + ". Инфляция " + Math.round(r * 100) + "%, все цены выросли.");
                updateStaticPrices();
                checkHouses();
            }

            /* ---------- биржа ---------- */
            function updateSectors() {
                for (var i = 0; i < 3; i++) {
                    var drift = (Math.random() - 0.5) * 0.016;
                    var cycle = Math.sin(S.t / 6 + i * 2.1) * 0.004;
                    S.prices[i] = Math.max(5, S.prices[i] * (1 + drift + cycle));
                    S.hist[i].push(S.prices[i]);
                    if (S.hist[i].length > 160) S.hist[i].shift();
                    if (S.tp[i] && S.shares[i] > 0 && S.prices[i] >= S.tp[i]) {
                        var sum = Math.round(S.shares[i] * S.prices[i]);
                        var basis = Math.round(S.stockCost[i] || 0);
                        var profit = sum - basis;
                        S.cash += sum;
                        var saleTax = profit > 0 ? Math.round(profit * CFG.TAX_RATE) : 0;
                        if (saleTax > 0) S.cash -= saleTax;
                        log("Тейк-профит: продано " + S.shares[i] + " акций («" + SECTOR_NAMES[i] +
                            "») по " + Math.round(S.prices[i]) + " ? = " + fmt(sum) + " ?, прибыль " + fmt(profit) + " ?" +
                            (saleTax > 0 ? ", налог 13% (акции): ?" + fmt(saleTax) + " ?" : ""));
                        S.shares[i] = 0;
                        S.stockCost[i] = 0;
                        S.tp[i] = null;
                        document.getElementById("herTP" + i).value = "";
                        blip(880, 0.15, 0.07);
                    }
                }
            }
            function direction(i) {
                var h = S.hist[i], n = h.length;
                if (n < 12) return 0;
                var a = h[n - 12], b = h[n - 1];
                if (b > a * 1.01) return 1;
                if (b < a * 0.99) return -1;
                return 0;
            }

            /* ---------- интерфейс ---------- */
            function updateHud() {
                document.getElementById("herMoney").textContent = fmt(S.cash);
                document.getElementById("herBank").textContent = fmt(S.dep);
                document.getElementById("herSav").textContent = fmt(S.sav);
                document.getElementById("herPop").textContent = S.pop;
                document.getElementById("herYear").textContent = Math.min(10, S.inflYear);
                document.getElementById("herTime").textContent = fmtTime(S.t) + " / " + CFG.GAME_MINUTES + ":00";
                document.getElementById("herInfl").textContent = Math.round(currentRate() * 100) + "%";
                document.getElementById("herHouses").textContent = S.houses;
                document.getElementById("herFoodPrice").textContent = fmt(foodPrice());
                document.getElementById("herUtilPrice").textContent = fmt(utilPrice());
                document.getElementById("herRestPrice").textContent = fmt(restPrice());
                document.getElementById("herClothPrice").textContent = fmt(clothPrice());
                document.getElementById("herMedPrice").textContent = fmt(medPrice());
                document.getElementById("herHousePrice").textContent = fmt(S.baseHouse);
                var st = SEASONS[Math.floor(S.t / 2.5) % 4];
                var se = document.getElementById("herSeason");
                se.textContent = "Сезон: " + st.name + " · Год " + S.inflYear + " из 10";
                se.className = "her-season-line " + st.cls;
            }
            function updateStaticPrices() { updateHud(); }

            function drawChart() {
                ctx.clearRect(0, 0, W, Hh);
                var st = SEASONS[Math.floor(S.t / 2.5) % 4];
                var bg = ctx.createLinearGradient(0, 0, 0, Hh);
                bg.addColorStop(0, st.g1); bg.addColorStop(1, st.g2);
                ctx.fillStyle = bg;
                ctx.fillRect(0, 0, W, Hh);
                var padL = 44, padB = 26, padT = 14, padR = 10;
                var gw = W - padL - padR, gh = Hh - padT - padB;
                var all = [];
                for (var i = 0; i < 3; i++) all = all.concat(S.hist[i]);
                if (!all.length) all = CFG.SECTOR_START.slice();
                var mn = Math.min.apply(null, all), mx = Math.max.apply(null, all);
                if (mx - mn < 10) { mx += 10; mn -= 10; }
                var span = mx - mn;
                ctx.fillStyle = "#555"; ctx.font = "11px Tahoma"; ctx.textAlign = "right";
                for (var g = 0; g <= 4; g++) {
                    var v = mn + span * g / 4;
                    var yy = padT + gh - gh * g / 4;
                    ctx.fillText(Math.round(v), padL - 6, yy + 4);
                    ctx.strokeStyle = "#e3e8ee"; ctx.lineWidth = 1;
                    ctx.beginPath(); ctx.moveTo(padL, yy); ctx.lineTo(W - padR, yy); ctx.stroke();
                }
                ctx.textAlign = "left";
                for (var s2 = 0; s2 < 3; s2++) {
                    var h = S.hist[s2];
                    if (h.length < 2) continue;
                    ctx.strokeStyle = SECTOR_COLORS[s2];
                    ctx.lineWidth = 2;
                    ctx.beginPath();
                    var xs = Math.max(159, h.length - 1);
                    for (var k = 0; k < h.length; k++) {
                        var x = padL + gw * k / xs;
                        var y = padT + gh - gh * (h[k] - mn) / span;
                        if (k === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
                    }
                    ctx.lineWidth = 2.5; ctx.lineJoin = "round";
                    ctx.shadowColor = SECTOR_COLORS[s2]; ctx.shadowBlur = 3;
                    ctx.stroke();
                    ctx.shadowBlur = 0;
                    ctx.lineTo(padL + gw * (h.length - 1) / xs, padT + gh);
                    ctx.lineTo(padL, padT + gh);
                    ctx.closePath();
                    ctx.fillStyle = SECTOR_COLORS[s2] + "1c";
                    ctx.fill();
                    var lastX = padL + gw * (h.length - 1) / xs;
                    var lastY = padT + gh - gh * (h[h.length - 1] - mn) / span;
                    if (S.tp[s2]) {
                        var ty = padT + gh - gh * (S.tp[s2] - mn) / span;
                        if (ty >= padT && ty <= padT + gh) {
                            ctx.strokeStyle = SECTOR_COLORS[s2];
                            ctx.setLineDash([4, 4]); ctx.lineWidth = 1;
                            ctx.beginPath(); ctx.moveTo(padL, ty); ctx.lineTo(W - padR, ty); ctx.stroke();
                            ctx.setLineDash([]);
                        }
                    }
                    var dir = direction(s2);
                    var arrow = dir > 0 ? "\u2191" : dir < 0 ? "\u2193" : "\u2192";
                    var dcol = dir > 0 ? "#2e8b57" : dir < 0 ? "#c0392b" : "#777";
                    ctx.fillStyle = SECTOR_COLORS[s2];
                    ctx.fillText(SECTOR_NAMES[s2] + ": " + Math.round(h[h.length - 1]) + " ? · акций " + S.shares[s2], padL + 4, padT + 12 + s2 * 15);
                    ctx.fillStyle = dcol;
                    ctx.font = "bold 14px Tahoma";
                    ctx.fillText(arrow, padL + 190 + s2 * 60, padT + 12 + s2 * 15);
                    ctx.font = "11px Tahoma";
                    ctx.fillStyle = SECTOR_COLORS[s2];
                    ctx.beginPath(); ctx.arc(lastX, lastY, 3, 0, Math.PI * 2); ctx.fill();
                }
                if (!running) {
                    ctx.fillStyle = "rgba(250,250,250,0.82)";
                    ctx.fillRect(0, 0, W, Hh);
                    ctx.fillStyle = "#3a4a5a";
                    ctx.textAlign = "center";
                    ctx.font = "bold 26px Tahoma";
                    if (paused) ctx.fillText("ПАУЗА", W / 2, Hh / 2 - 30);
                    else ctx.fillText("Наследие", W / 2, Hh / 2 - 40);
                    ctx.font = "15px Tahoma";
                    if (S.over === 2) ctx.fillText("GAME OVER — всё население погибло", W / 2, Hh / 2);
                    else if (S.over === 1) ctx.fillText("Победа! Итог: " + fmt(netWorth()) + " ?", W / 2, Hh / 2);
                    else if (S.over === 3) ctx.fillText("Время вышло. Итог: " + fmt(netWorth()) + " ?", W / 2, Hh / 2);
                    else ctx.fillText("Нажмите «Начать/Продолжить», чтобы играть", W / 2, Hh / 2);
                    ctx.textAlign = "left";
                }
            }

            function netWorth() {
                var v = S.cash + S.dep + S.sav;
                for (var i = 0; i < 3; i++) v += S.shares[i] * S.prices[i];
                return v;
            }

            /* ---------- цикл ---------- */
            function tick() {
                var now = (new Date()).getTime();
                if (!running || paused) { lastTick = now; return; }
                if (!lastTick) lastTick = now;
                var dtSec = (now - lastTick) / 1000; // реальное время без обрезки
                lastTick = now;
                var dtMin = dtSec / 60;
                if (S.over) { drawChart(); return; }
                S.t += dtMin;
                if (S.pop <= 0) {
                    S.over = 2; running = false;
                    log("GAME OVER: всё население погибло.");
                    saveState(); updateHud(); drawChart();
                    showExpenseSummary();
                    return;
                }
                if (!S.popLate && S.t >= CFG.POP_LATE_AT) {
                    S.pop = CFG.POP_LATE; S.popLate = true;
                    S.baseHouse = Math.round(S.baseHouse * 2);
                    log("Население выросло до " + S.pop + " человек. Цены выросли в 2 раза: еда " +
                        fmt(foodPrice()) + " ?, ЖКХ: " + fmt(utilPrice()) + " ?, дом: " + fmt(S.baseHouse) + " ?.");
                }
                if (S.t >= S.nextUtil) payUtil();
                if (S.t >= S.nextFood) payFood();
                if (!S.nextRest) S.nextRest = S.t + CFG.REST_EVERY_MIN;
                if (!S.nextCloth) S.nextCloth = S.t + CFG.CLOTH_EVERY_MIN;
                if (!S.nextMed) S.nextMed = S.t + CFG.MED_EVERY_MIN;
                if (S.t >= S.nextRest) payRest();
                if (S.t >= S.nextCloth) payCloth();
                if (S.t >= S.nextMed) payMed();
                while (S.t >= S.inflYear * CFG.YEAR_MINUTES && S.inflYear <= 10) yearEnd();
                if (S.pop <= 0) {
                    S.over = 2; running = false;
                    log("GAME OVER: всё население погибло.");
                    saveState(); updateHud(); drawChart();
                    showExpenseSummary();
                    return;
                }
                updateSectors();
                if (S.t >= CFG.GAME_MINUTES) {
                    S.t = CFG.GAME_MINUTES;
                    S.over = 3; running = false;
                    var worth = netWorth();
                    if (worth > CFG.START_MONEY) {
                        S.over = 1;
                        log("Игра пройдена! Итог: " + fmt(worth) + " ? — больше наследства!");
                    } else {
                        log("Время вышло. Итог: " + fmt(worth) + " ? (меньше наследства).");
                    }
                    saveState();
                    showExpenseSummary();
                }
                updateHud();
                drawChart();
                if (Math.floor(S.t * 10) % 5 === 0) saveState();
            }

            /* ---------- действия игрока ---------- */
            function num(id) {
                var v = parseFloat(String(document.getElementById(id).value).replace(/\s/g, "").replace(",", "."));
                return isNaN(v) ? 0 : v;
            }
            function bindControls() {
                document.getElementById("herBuyFood").onclick = function () {
                    if (!S || S.over) return;
                    var price = foodPrice();
                    if (S.cash < price) { log("Не хватает денег на еду (" + fmt(price) + " ?)"); return; }
                    S.cash -= price;
                    log("Досрочная покупка еды: ?" + fmt(price) + " ?");
                    S.nextFood = S.t + CFG.FOOD_EVERY_SEC / 60;
                    updateHud();
                };
                document.getElementById("herPayUtil").onclick = function () {
                    if (!S || S.over) return;
                    var price = utilPrice();
                    if (S.cash < price) { log("Не хватает денег на ЖКХ (" + fmt(price) + " ?)"); return; }
                    S.cash -= price;
                    log("Коммунальные платежи оплачены: ?" + fmt(price) + " ?");
                    S.nextUtil = S.t + CFG.UTIL_EVERY_SEC / 60;
                    updateHud();
                };
                document.getElementById("herPayRest").onclick = function () {
                    if (!S || S.over) return;
                    payRest(); updateHud();
                };
                document.getElementById("herPayCloth").onclick = function () {
                    if (!S || S.over) return;
                    payCloth(); updateHud();
                };
                document.getElementById("herPayMed").onclick = function () {
                    if (!S || S.over) return;
                    payMed(); updateHud();
                };
                document.getElementById("herBuyHouse").onclick = function () {
                    if (!S || S.over) return;
                    if (S.houses >= CFG.HOUSES_NEEDED) { log("Оба дома уже куплены."); return; }
                    var price = S.baseHouse;
                    if (S.cash < price) { log("Не хватает денег на дом (" + fmt(price) + " ?)"); return; }
                    S.cash -= price;
                    S.houses++;
                    log("Куплен дом №" + S.houses + ": ?" + fmt(price) + " ?");
                    updateHud();
                };
                document.getElementById("herBankPut").onclick = function () {
                    if (!S || S.over) return;
                    var v = num("herBankAmt");
                    if (v <= 0 || v > S.cash) { log("Некорректная сумма вклада"); return; }
                    S.cash -= v; S.dep += v;
                    log("Во вклад: ?" + fmt(v) + " ? (снять в конце года " + S.inflYear + ")");
                    updateHud();
                };
                document.getElementById("herSavPut").onclick = function () {
                    if (!S || S.over) return;
                    var v = num("herSavAmt");
                    if (v <= 0 || v > S.cash) { log("Некорректная сумма"); return; }
                    S.cash -= v; S.sav += v;
                    log("На накопительный счёт: ?" + fmt(v) + " ?");
                    updateHud();
                };
                document.getElementById("herSavTake").onclick = function () {
                    if (!S) return;
                    var v = num("herSavAmt");
                    if (v <= 0 || v > S.sav) { log("Некорректная сумма"); return; }
                    S.sav -= v; S.cash += v;
                    log("С накопительного счёта: +" + fmt(v) + " ?");
                    updateHud();
                };
                var buys = document.querySelectorAll(".herBuyS");
                for (var b = 0; b < buys.length; b++) (function (btn) {
                    btn.onclick = function () {
                        if (!S || S.over) return;
                        var i = +btn.getAttribute("data-sec");
                        var cnt = Math.floor(num("herSh" + i));
                        if (cnt <= 0) return;
                        if (S.shares[i] + cnt > CFG.SECTOR_MAX) cnt = CFG.SECTOR_MAX - S.shares[i];
                        var cost = Math.round(cnt * S.prices[i]);
                        if (cost > S.cash) { log("Не хватает денег на акции («" + SECTOR_NAMES[i] + "»): нужно " + fmt(cost) + " ?"); return; }
                        S.cash -= cost;
                        S.shares[i] += cnt;
                        S.stockCost[i] = (S.stockCost[i] || 0) + cost;
                        log("Куплено " + cnt + " акций («" + SECTOR_NAMES[i] + "») за " + fmt(cost) + " ?");
                        updateHud();
                    };
                })(buys[b]);
                var sells = document.querySelectorAll(".herSellS");
                for (var c = 0; c < sells.length; c++) (function (btn) {
                    btn.onclick = function () {
                        if (!S || S.over) return;
                        var i = +btn.getAttribute("data-sec");
                        if (!S.shares[i]) { log("Акций сектора «" + SECTOR_NAMES[i] + "» нет."); return; }
                        var sum = Math.round(S.shares[i] * S.prices[i]);
                        var basis = Math.round(S.stockCost[i] || 0);
                        var profit = sum - basis;
                        S.cash += sum;
                        var saleTax = profit > 0 ? Math.round(profit * CFG.TAX_RATE) : 0;
                        if (saleTax > 0) S.cash -= saleTax;
                        log("Продано " + S.shares[i] + " акций («" + SECTOR_NAMES[i] + "») за " + fmt(sum) + " ?" +
                            (profit >= 0 ? ", прибыль " + fmt(profit) + " ?" : ", убыток " + fmt(-profit) + " ?") +
                            (saleTax > 0 ? ", налог 13% (акции): ?" + fmt(saleTax) + " ?" : ""));
                        S.shares[i] = 0;
                        S.stockCost[i] = 0;
                        updateHud();
                    };
                })(sells[c]);
                for (var tp = 0; tp < 3; tp++) (function (i) {
                    document.getElementById("herTP" + i).onchange = function () {
                        if (!S) return;
                        var v = parseFloat(this.value.replace(",", "."));
                        S.tp[i] = (isNaN(v) || v <= 0) ? null : v;
                        log(S.tp[i] ? "Тейк-профит «" + SECTOR_NAMES[i] + "»: продать по " + Math.round(S.tp[i]) + " ?"
                                    : "Тейк-профит «" + SECTOR_NAMES[i] + "» снят");
                    };
                })(tp);
                document.getElementById("herPause").onclick = function () {
                    if (!S) { startGame(); return; }
                    if (S.over) return;
                    paused = !paused;
                    this.textContent = paused ? "Продолжить" : "Пауза";
                    lastTick = 0;
                    drawChart();
                };
                var startBtn = document.getElementById("herStart");
                if (startBtn) startBtn.onclick = function () { startGame(); };
                document.getElementById("herMusic").onchange = function () {
                    musicOn = this.checked;
                    if (musicOn && running) startMusic(); else stopMusic();
                };
                document.getElementById("herSave").onclick = function () {
                    if (S) { saveState(); log("Прогресс сохранён в куки. Можно закрыть страницу."); }
                    paused = true;
                    var btn = document.getElementById("herPause");
                    if (btn) btn.textContent = "Продолжить";
                    drawChart();
                };
            }

            /* ---------- старт/стоп ---------- */
            function showStartPrompt() {
                ctx.fillStyle = "rgba(20,40,70,0.6)";
                ctx.fillRect(0, 0, W, Hh);
                ctx.fillStyle = "#fff";
                ctx.textAlign = "center";
                ctx.font = "bold 26px Tahoma";
                ctx.fillText("Наследие", W / 2, Hh / 2 - 40);
                ctx.font = "15px Tahoma";
                ctx.fillText("3 000 000 ? · 10 лет · вклад, накопительный счёт и биржа", W / 2, Hh / 2);
                ctx.fillText("Нажмите кнопку «Начать игру»", W / 2, Hh / 2 + 30);
                ctx.textAlign = "left";
            }
            function startGame() {
                if (running) return;
                audioCtx();
                if (!S) {
                    var saved = loadState();
                    if (saved) {
                        if (confirm("Найден сохранённый прогресс: " + fmtTime(saved.t) + ", " + fmt(saved.cash) + " ?.\nПродолжить игру?")) {
                            S = saved;
                            if (typeof S.baseRest !== "number") S.baseRest = CFG.REST_PRICE;
                            if (typeof S.baseCloth !== "number") S.baseCloth = CFG.CLOTH_PRICE;
                            if (typeof S.baseMed !== "number") S.baseMed = CFG.MED_PRICE;
                            if (typeof S.spent !== "number") S.spent = 0;
                            S.nextFood = S.t + CFG.FOOD_EVERY_SEC / 60;
                            S.nextUtil = S.t + CFG.UTIL_EVERY_SEC / 60;
                            if (S.nextCloth < S.t) S.nextCloth = S.t + CFG.CLOTH_EVERY_MIN;
                            if (S.nextMed < S.t) S.nextMed = S.t + CFG.MED_EVERY_MIN;
                            if (S.nextRest < S.t) S.nextRest = S.t + CFG.REST_EVERY_MIN;
                        } else { clearCookie(); S = freshState(); log("Новая игра. Наследство: " + fmt(CFG.START_MONEY) + " ?"); }
                    } else {
                        S = freshState();
                        log("Новая игра. Наследство: " + fmt(CFG.START_MONEY) + " ?");
                        log("Не забудьте: первый дом — к концу 1-го года, еда каждые 20 сек, ЖКХ каждые 80 сек.");
                    }
                }
                running = true;
                var hsb = document.getElementById("herStart"); if (hsb) hsb.style.display = "none"; paused = false;
                document.getElementById("herPause").textContent = "Пауза";
                lastTick = 0;
                if (musicOn) startMusic();
                if (!timer) timer = setInterval(tick, 200);
                updateHud();
            }
            function stopAll() {
                running = false;
                if (S && !S.over) saveState();
                stopMusic();
                if (S) { paused = true; drawChart(); }
                else showStartPrompt();
                var btn = document.getElementById("herPause");
                if (btn) btn.textContent = "Продолжить";
                var sb2 = document.getElementById("herStart");
                if (sb2) sb2.style.display = "";
            }
            function start() {
                bindControls();
                if (!S) showStartPrompt();
                else drawChart();
            }

            return { start: start, stop: stopAll };
        })();

                /* ==================================================
           КОРОТКИЕ НАРДЫ
           ================================================== */
        var Nards = (function () {
            var boardEl = document.getElementById("nbWrap");
            if (!boardEl) return { start: function () {}, stop: function () {} };
            var statusEl = document.getElementById("nardStatus");
            var passBtn = document.getElementById("nardPass");
            var modeSel = document.getElementById("nardMode");
            var netPanel = document.getElementById("nardNetPanel");
            var netCodeInput = document.getElementById("nardNetCode");
            var netInfoEl = document.getElementById("nardNetInfo");
            var netChatBox = document.getElementById("nardChatBox");
            var netChatLog = document.getElementById("nardChatLog");
            var netChatInput = document.getElementById("nardChatInput");
            var musicBtn = document.getElementById("nardMusicBtn");
            var mode = "pc", state = null, sel = null, aiTimer = null;
            var bgCode = null, bgRole = null, bgCount = -1, bgTimer = null, bgSeen = 0;

            /* --- правила --- */
            function rollDice() {
                var a = 1 + Math.floor(Math.random() * 6), b = 1 + Math.floor(Math.random() * 6);
                return (a === b) ? [a, a, a, a] : (a > b ? [a, b] : [b, a]);
            }
            function startState() {
                return {
                    pts: [0, -2, 0, 0, 0, 0, 5, 0, 3, 0, 0, 0, -5, 5, 0, 0, 0, -3, 0, -5, 0, 0, 0, 0, 2],
                    wbar: 0, bbar: 0, woff: 0, boff: 0,
                    turn: "w", dice: rollDice(), over: 0, lastFrom: -1, lastTo: -1
                };
            }
            function isOpen(s, pl, t2) { var c = s.pts[t2]; return pl === "w" ? c >= -1 : c <= 1; }
            function allHome(s, pl) {
                var p;
                if (pl === "w") {
                    if (s.wbar > 0) return false;
                    for (p = 7; p <= 24; p++) if (s.pts[p] > 0) return false;
                    return true;
                }
                if (s.bbar > 0) return false;
                for (p = 1; p <= 18; p++) if (s.pts[p] < 0) return false;
                return true;
            }
            function farthest(s, pl) {
                var best = 0, p;
                if (pl === "w") { for (p = 1; p <= 6; p++) if (s.pts[p] > 0) best = p; }
                else { for (p = 24; p >= 19; p--) if (s.pts[p] < 0) best = p; }
                return best;
            }
            function legalMoves(s) {
                var res = [], pl = s.turn, i, d, p, t2;
                var fromBar = (pl === "w") ? s.wbar > 0 : s.bbar > 0;
                for (i = 0; i < s.dice.length; i++) {
                    d = s.dice[i];
                    if (fromBar) {
                        t2 = (pl === "w") ? 25 - d : d;
                        if (isOpen(s, pl, t2)) res.push({ from: (pl === "w" ? 25 : 0), to: t2, die: d });
                        continue;
                    }
                    for (p = 1; p <= 24; p++) {
                        var own = s.pts[p];
                        if (pl === "w" ? own <= 0 : own >= 0) continue;
                        t2 = (pl === "w") ? p - d : p + d;
                        if (t2 >= 1 && t2 <= 24) { if (isOpen(s, pl, t2)) res.push({ from: p, to: t2, die: d }); }
                        else if (pl === "w" && t2 <= 0 && allHome(s, pl)) {
                            if (p === d || (d > p && farthest(s, pl) === p)) res.push({ from: p, to: 0, die: d });
                        } else if (pl === "b" && t2 >= 25 && allHome(s, pl)) {
                            var bp = 25 - p;
                            if (bp === d || (d > bp && farthest(s, pl) === p)) res.push({ from: p, to: 25, die: d });
                        }
                    }
                }
                return res;
            }
            function switchTurn(st) {
                st.turn = (st.turn === "w") ? "b" : "w";
                st.dice = rollDice();
                st.lastFrom = -1; st.lastTo = -1;
            }
            function applyMove(s, from, to, die) {
                var pl = s.turn;
                var st = { pts: s.pts.slice(), wbar: s.wbar, bbar: s.bbar, woff: s.woff, boff: s.boff,
                           turn: pl, dice: s.dice.slice(), over: 0, lastFrom: from, lastTo: to };
                var hit = false, c;
                if (from === 25) st.wbar--; else if (from === 0) st.bbar--;
                else st.pts[from] += (pl === "w" ? -1 : 1);
                if (to === 0) st.woff++;
                else if (to === 25) st.boff++;
                else {
                    c = st.pts[to] || 0;
                    if (pl === "w" && c === -1) { st.bbar++; st.pts[to] = 1; hit = true; }
                    else if (pl === "b" && c === 1) { st.wbar++; st.pts[to] = -1; hit = true; }
                    else st.pts[to] = c + (pl === "w" ? 1 : -1);
                }
                var idx = st.dice.indexOf(die);
                if (idx >= 0) st.dice.splice(idx, 1);
                if (st.woff === 15) st.over = 1;
                else if (st.boff === 15) st.over = 2;
                if (!st.over && (st.dice.length === 0 || legalMoves(st).length === 0)) switchTurn(st);
                return { st: st, hit: hit };
            }

            /* --- звуки --- */
            var NardSnd = (function () {
                var ctx = null;
                function get() {
                    try {
                        ctx = ctx || new (window.AudioContext || window.webkitAudioContext)();
                        if (ctx && ctx.state === "suspended") ctx.resume();
                    } catch (e) {}
                    return ctx;
                }
                function tone(f, t2, dur, vol) {
                    var o = ctx.createOscillator(), g = ctx.createGain();
                    o.type = "sine"; o.frequency.value = f;
                    g.gain.setValueAtTime(0.0001, t2);
                    g.gain.exponentialRampToValueAtTime(vol, t2 + 0.01);
                    g.gain.exponentialRampToValueAtTime(0.0001, t2 + dur);
                    o.connect(g); g.connect(ctx.destination);
                    o.start(t2); o.stop(t2 + dur + 0.02);
                }
                return {
                    click: function () { var c = get(); if (c) tone(500, c.currentTime, 0.06, 0.15); },
                    dice: function () { var c = get(); if (!c) return; var t2 = c.currentTime; tone(220, t2, 0.08, 0.2); tone(330, t2 + 0.09, 0.08, 0.2); },
                    move: function () { var c = get(); if (c) tone(700, c.currentTime, 0.07, 0.15); },
                    hit: function () { var c = get(); if (!c) return; var t2 = c.currentTime; tone(300, t2, 0.1, 0.2); tone(180, t2 + 0.08, 0.14, 0.2); },
                    win: function () { var c = get(); if (!c) return; var t2 = c.currentTime; tone(523, t2, 0.15, 0.2); tone(659, t2 + 0.15, 0.15, 0.2); tone(784, t2 + 0.3, 0.3, 0.25); }
                };
            })();

            /* --- своя музыка: ре-минор, щипковый мотив --- */
            var nmOn = false, nmCtx = null, nmMaster = null, nmTimer = null, nmChord = 0;
            var NM_STEP = 5000;
            function nmCtxGet() {
                if (!nmCtx) {
                    var AC = window.AudioContext || window.webkitAudioContext;
                    if (!AC) return null;
                    nmCtx = new AC();
                    nmMaster = nmCtx.createGain();
                    nmMaster.gain.value = 0;
                    nmMaster.connect(nmCtx.destination);
                }
                if (nmCtx.state === "suspended") nmCtx.resume();
                return nmCtx;
            }
            function nmPluck(f, t2, dur, vol) {
                var o = nmCtx.createOscillator(), g = nmCtx.createGain();
                o.type = "triangle"; o.frequency.value = f;
                g.gain.setValueAtTime(0.0001, t2);
                g.gain.linearRampToValueAtTime(vol, t2 + 0.02);
                g.gain.exponentialRampToValueAtTime(0.001, t2 + dur);
                o.connect(g); g.connect(nmMaster);
                o.start(t2); o.stop(t2 + dur + 0.05);
            }
            function nmStep() {
                var ctx = nmCtxGet();
                if (!ctx || !nmOn) return;
                var t2 = ctx.currentTime + 0.05;
                var chords = [
                    [146.83, 220, 293.66],
                    [116.54, 174.61, 233.08],
                    [130.81, 196, 261.63],
                    [110, 164.81, 220]
                ];
                var ch = chords[nmChord % chords.length]; nmChord++;
                for (var i = 0; i < ch.length; i++) nmPluck(ch[i], t2 + i * 0.05, NM_STEP / 1000 + 0.6, 0.04);
                var scale = [293.66, 349.23, 392, 440, 523.25, 587.33];
                var n = 4 + Math.floor(Math.random() * 4);
                for (var k = 0; k < n; k++) nmPluck(scale[Math.floor(Math.random() * scale.length)], t2 + Math.random() * (NM_STEP / 1000 - 0.6), 1.2, 0.07);
            }
            function NardMusicStop() {
                nmOn = false;
                if (nmTimer) { clearInterval(nmTimer); nmTimer = null; }
                if (nmCtx && nmMaster) {
                    var t2 = nmCtx.currentTime;
                    nmMaster.gain.cancelScheduledValues(t2);
                    nmMaster.gain.setValueAtTime(nmMaster.gain.value, t2);
                    nmMaster.gain.linearRampToValueAtTime(0.0001, t2 + 1);
                }
                if (musicBtn) musicBtn.textContent = "Музыка: выкл";
            }
            musicBtn.onclick = function () {
                if (!nmOn) {
                    var ctx = nmCtxGet();
                    if (!ctx) { netInfoEl.textContent = "Браузер не поддерживает звук"; return; }
                    nmOn = true;
                    var t2 = ctx.currentTime;
                    nmMaster.gain.cancelScheduledValues(t2);
                    nmMaster.gain.setValueAtTime(nmMaster.gain.value, t2);
                    nmMaster.gain.linearRampToValueAtTime(0.9, t2 + 1.2);
                    nmStep();
                    if (nmTimer) clearInterval(nmTimer);
                    nmTimer = setInterval(nmStep, NM_STEP);
                    musicBtn.textContent = "Музыка: вкл";
                } else NardMusicStop();
            };

            /* --- доска --- */
            var cells = {}, stacks = {}, barW = null, barB = null, trayW = null, trayB = null;
            var diceEl = document.getElementById("nbDice");
            (function buildBoard() {
                var fL = document.getElementById("nbFieldL"), fR = document.getElementById("nbFieldR");
                barW = document.getElementById("nbBarW");
                barB = document.getElementById("nbBarB");
                trayW = document.getElementById("nbTrayW");
                trayB = document.getElementById("nbTrayB");
                function mkPoint(pt) {
                    var d = document.createElement("div");
                    d.className = "nb-pt " + (pt <= 12 ? "nb-bot" : "nb-top") + " " + (pt % 2 === 0 ? "nb-light" : "nb-dark");
                    d.setAttribute("data-pt", pt);
                    var tri = document.createElement("div");
                    tri.className = "nb-tri";
                    d.appendChild(tri);
                    var st = document.createElement("div");
                    st.className = "nb-stack";
                    d.appendChild(st);
                    stacks[pt] = st;
                    cells[pt] = d;
                    d.onclick = (function (p) { return function () { cellClick(p); }; })(pt);
                    return d;
                }
                function mkCol(parent) {
                    var col = document.createElement("div");
                    col.className = "nb-col";
                    parent.appendChild(col);
                    return col;
                }
                var leftCols = [[13, 12], [14, 11], [15, 10], [16, 9], [17, 8], [18, 7]];
                var rightCols = [[19, 6], [20, 5], [21, 4], [22, 3], [23, 2], [24, 1]];
                var i, col;
                for (i = 0; i < 6; i++) {
                    col = mkCol(fL);
                    col.appendChild(mkPoint(leftCols[i][0]));
                    col.appendChild(mkPoint(leftCols[i][1]));
                }
                for (i = 0; i < 6; i++) {
                    col = mkCol(fR);
                    col.appendChild(mkPoint(rightCols[i][0]));
                    col.appendChild(mkPoint(rightCols[i][1]));
                }
                if (barW) barW.onclick = function () { cellClick(25); };
                if (barB) barB.onclick = function () { cellClick(0); };
                if (trayW) trayW.onclick = function () { cellClick(0); };
                if (trayB) trayB.onclick = function () { cellClick(25); };
            })();

            function layStack(cont, fixed) {
                var kids = [], k;
                for (k = 0; k < cont.childNodes.length; k++) {
                    var ch = cont.childNodes[k];
                    if (ch.className && String(ch.className).indexOf("nb-chip") >= 0) kids.push(ch);
                }
                var n = kids.length;
                if (n < 2) return;
                var chH = kids[0].offsetHeight || 30;
                var gap = 2;
                if (!fixed) {
                    var avail = cont.clientHeight - chH;
                    gap = Math.min(2, avail / (n - 1));
                    if (!isFinite(gap) || isNaN(gap)) gap = 2;
                    if (gap < -chH * 0.55) gap = -chH * 0.55;
                }
                for (k = 1; k < n; k++) kids[k].style.marginTop = (Math.round(gap * 10) / 10) + "px";
            }
            function fillStack(cont, n, cls, cap) {
                cont.innerHTML = "";
                for (var i2 = 0; i2 < n; i2++) {
                    var ch = document.createElement("div");
                    ch.className = "nb-chip " + cls;
                    cont.appendChild(ch);
                }
                layStack(cont, cap);
                if (n > (cap ? 6 : 8) && cont.lastChild) {
                    var c2 = document.createElement("div");
                    c2.className = "nb-cnt";
                    c2.textContent = n;
                    cont.lastChild.appendChild(c2);
                }
            }
            function renderDice() {
                if (!diceEl) return;
                diceEl.innerHTML = "";
                if (!state || !state.dice || !state.dice.length) return;
                var shown = (state.dice.length >= 3) ? [state.dice[0], state.dice[0]] : state.dice.slice(0, 2);
                var MAP = { 1: [1], 2: [2, 5], 3: [2, 1, 5], 4: [2, 3, 4, 5], 5: [2, 3, 1, 4, 5], 6: [2, 3, 6, 7, 4, 5] };
                for (var i3 = 0; i3 < shown.length; i3++) {
                    var die = document.createElement("div");
                    die.className = "nb-die";
                    var arr = MAP[shown[i3]] || [];
                    for (var k2 = 0; k2 < arr.length; k2++) {
                        var pip = document.createElement("i");
                        pip.className = "nb-pip-" + arr[k2];
                        die.appendChild(pip);
                    }
                    diceEl.appendChild(die);
                }
            }

            function render() {
                if (!state) return;
                var p, el, i;
                for (p = 1; p <= 24; p++) {
                    el = cells[p]; if (!el) continue;
                    el.classList.remove("nb-sel", "nb-tgt", "nb-last");
                    var c = state.pts[p];
                    var st = stacks[p];
                    if (st) {
                        if (c > 0) fillStack(st, c, "w", false);
                        else if (c < 0) fillStack(st, -c, "b", false);
                        else st.innerHTML = "";
                    }
                }
                fillStack(barW, state.wbar, "w", true);
                fillStack(barB, state.bbar, "b", true);
                fillStack(trayW, state.woff, "w", true);
                fillStack(trayB, state.boff, "b", true);
                if (state.lastFrom >= 1 && state.lastFrom <= 24 && cells[state.lastFrom]) cells[state.lastFrom].classList.add("nb-last");
                if (state.lastTo >= 1 && state.lastTo <= 24 && cells[state.lastTo]) cells[state.lastTo].classList.add("nb-last");
                if (sel) {
                    if (sel.from === 25) { if (barW) barW.classList.add("nb-sel"); }
                    else if (sel.from === 0) { if (barB) barB.classList.add("nb-sel"); }
                    else if (cells[sel.from]) cells[sel.from].classList.add("nb-sel");
                    var topChip = (sel.from === 25) ? barW : ((sel.from === 0) ? barB : stacks[sel.from]);
                    if (topChip && topChip.lastChild) topChip.lastChild.classList.add("nb-selc");
                    for (i = 0; i < sel.moves.length; i++) {
                        var t2 = sel.moves[i].to;
                        if (t2 >= 1 && t2 <= 24 && cells[t2]) cells[t2].classList.add("nb-tgt");
                        else if (t2 === 0 && trayW) trayW.classList.add("nb-tgt");
                        else if (t2 === 25 && trayB) trayB.classList.add("nb-tgt");
                    }
                }
                renderDice();
                var nm = state.turn === "w" ? "Белые" : "Чёрные";
                var txt;
                if (state.over) txt = state.over === 1 ? "Победили белые!" : "Победили чёрные!";
                else txt = "Ход: " + nm + " · кубики: " + state.dice.join(" · ") +
                           " · выведено: " + state.woff + "/15 Б и " + state.boff + "/15 Ч" +
                           (state.wbar || state.bbar ? " · бар: " + state.wbar + "/" + state.bbar : "");
                statusEl.textContent = txt;
                var mine = (mode === "net") ? (state.turn === bgRole) : (mode === "pc" ? state.turn === "w" : true);
                passBtn.disabled = state.over || !state.dice.length || legalMoves(state).length > 0 || !mine;
            }

            /* --- клики и ходы --- */
            function cellClick(pt) {
                if (!state || state.over) return;
                if (mode === "net") { if (!bgCode || !bgRole || state.turn !== bgRole) return; }
                else if (mode === "pc" && state.turn === "b") return;
                if (sel && pt === sel.from) { sel = null; render(); return; }
                if (sel) {
                    for (var i = 0; i < sel.moves.length; i++) {
                        if (sel.moves[i].to === pt) { doMove(sel.moves[i]); return; }
                    }
                }
                var srcOk = (pt === 25 && state.wbar > 0) || (pt === 0 && state.bbar > 0) ||
                            ((pt >= 1 && pt <= 24) && (state.turn === "w" ? state.pts[pt] > 0 : state.pts[pt] < 0));
                if (srcOk) {
                    var ms = legalMoves(state).filter(function (m) { return m.from === pt; });
                    if (ms.length) { sel = { from: pt, moves: ms }; NardSnd.click(); }
                } else sel = null;
                render();
            }
            function doMove(mv) {
                sel = null;
                if (mode === "net") {
                    nardReq("bgmove&code=" + encodeURIComponent(bgCode) +
                            "&from=" + mv.from + "&to=" + mv.to + "&die=" + mv.die, function (d) {
                        if (!d || !d.ok) { netInfoEl.textContent = (d && d.err) || "Ход отклонён"; return; }
                        applyNet(d);
                    });
                    render();
                    return;
                }
                var r = applyMove(state, mv.from, mv.to, mv.die);
                state = r.st;
                if (r.hit) NardSnd.hit(); else NardSnd.move();
                if (state.over) NardSnd.win();
                render();
                if (mode === "pc" && state.turn === "b" && !state.over) aiTimer = setTimeout(aiStep, 650);
            }
            function passTurn() {
                if (!state || state.over || !state.dice.length) return;
                if (legalMoves(state).length) return;
                switchTurn(state);
                render();
                if (mode === "pc" && state.turn === "b" && !state.over) aiTimer = setTimeout(aiStep, 650);
            }

            /* --- компьютер (чёрные) --- */
            function aiStep() {
                aiTimer = null;
                if (!state || state.over || mode !== "pc" || state.turn !== "b") return;
                if (!state.dice.length || legalMoves(state).length === 0) {
                    switchTurn(state); render(); return;
                }
                var mvs = legalMoves(state), best = mvs[0], bestSc = -1e9, i;
                for (i = 0; i < mvs.length; i++) {
                    var r = applyMove(state, mvs[i].from, mvs[i].to, mvs[i].die);
                    var sc = aiScore(r.st) + (r.hit ? 100 : 0);
                    if (sc > bestSc) { bestSc = sc; best = mvs[i]; }
                }
                var rr = applyMove(state, best.from, best.to, best.die);
                state = rr.st;
                if (rr.hit) NardSnd.hit(); else NardSnd.move();
                if (state.over) NardSnd.win();
                render();
                if (!state.over && state.turn === "b") aiTimer = setTimeout(aiStep, 650);
            }
            function aiScore(st) {
                var sc = st.boff * 40 - st.woff * 40, p, c;
                for (p = 1; p <= 24; p++) {
                    c = st.pts[p];
                    if (c === -1) sc -= 4; else if (c <= -2) sc += 3;
                    if (c === 1) sc -= 2; else if (c >= 2) sc += 1;
                }
                for (p = 19; p <= 24; p++) if (st.pts[p] < 0) sc += 3;
                return sc;
            }

            /* --- сеть --- */
            var pageFile = (location.pathname.match(/[^\\/]+$/) || ["WebForm4.aspx"])[0];
            var nardPtok = null;
            try { nardPtok = sessionStorage.getItem("nardPtok"); } catch (e) {}
            if (!nardPtok) {
                nardPtok = "p" + Math.random().toString(36).slice(2, 10) + (new Date().getTime()).toString(36);
                try { sessionStorage.setItem("nardPtok", nardPtok); } catch (e) {}
            }
            function nardReq(params, cb) {
                var x = new XMLHttpRequest();
                x.open("GET", pageFile + "?op=" + params + "&ptok=" + encodeURIComponent(nardPtok) + "&t=" + (new Date().getTime()), true);
                x.onreadystatechange = function () {
                    if (x.readyState !== 4 || x.status !== 200) return;
                    var d; try { d = JSON.parse(x.responseText); } catch (e) { return; }
                    if (cb) cb(d);
                };
                x.send();
            }
            function parseNet(d) {
                return {
                    pts: [0].concat(d.board || []), wbar: d.wbar || 0, bbar: d.bbar || 0, woff: d.woff || 0, boff: d.boff || 0,
                    turn: d.turn || "w", dice: d.dice || [], over: d.over || 0,
                    lastFrom: (typeof d.lastfrom === "number") ? d.lastfrom : -1,
                    lastTo: (typeof d.lastto === "number") ? d.lastto : -1
                };
            }
            function applyNet(d) {
                if (typeof d.count === "number" && d.count < bgCount) return;
                state = parseNet(d);
                bgCount = d.count;
                sel = null;
                if (d.chat) bgChatApply(d.chat);
                render();
                if (d.over) NardMusicStop();
            }
            function bgStartPoll() {
                if (bgTimer) clearInterval(bgTimer);
                bgTimer = setInterval(function () {
                    if (mode !== "net" || !bgCode || document.hidden) return;
                    nardReq("bgpoll&code=" + encodeURIComponent(bgCode), function (d) {
                        if (!d || !d.ok) return;
                        if (d.count !== bgCount) applyNet(d);
                        else if (d.chat && d.chat.length) bgChatApply(d.chat);
                    });
                }, 1800);
            }
            function bgChatApply(chat) {
                if (!netChatLog) return;
                for (var i = 0; i < chat.length; i++) {
                    var parts = String(chat[i]).split("|");
                    if (parts.length < 3) continue;
                    var id = parseInt(parts[0], 10) || 0;
                    if (id <= bgSeen) continue;
                    bgSeen = id;
                    var who = parts[1] === "w" ? "Белые" : "Чёрные";
                    if (bgRole && parts[1] === bgRole) who = "Вы";
                    var div = document.createElement("div");
                    div.textContent = who + ": " + parts.slice(2).join("|");
                    netChatLog.appendChild(div);
                }
                while (netChatLog.childNodes.length > 200) netChatLog.removeChild(netChatLog.firstChild);
                netChatLog.scrollTop = netChatLog.scrollHeight;
            }
            function bgChatSend() {
                var t2 = (netChatInput.value || "").trim();
                if (!t2 || !bgCode) return;
                netChatInput.value = "";
                nardReq("bgchat&code=" + encodeURIComponent(bgCode) + "&text=" + encodeURIComponent(t2), function (d) {});
            }
            document.getElementById("nardNetCreate").onclick = function () {
                nardReq("bgcreate", function (d) {
                    if (!d || !d.ok) { netInfoEl.textContent = "Ошибка: " + ((d && d.err) || "сервер не ответил"); return; }
                    bgCode = d.code; bgRole = d.role || "w"; bgCount = d.count; bgSeen = 0;
                    netChatBox.style.display = "block";
                    applyNet(d);
                    netInfoEl.textContent = "Код партии: " + bgCode + " — " + (bgRole === "w" ? "вы играете белыми" : "вы играете чёрными");
                    bgStartPoll();
                });
            };
            document.getElementById("nardNetJoin").onclick = function () {
                var code = (netCodeInput.value || "").trim().toUpperCase();
                if (!code) { netInfoEl.textContent = "Введите код партии"; return; }
                nardReq("bgjoin&code=" + encodeURIComponent(code), function (d) {
                    if (!d || !d.ok) { netInfoEl.textContent = "Ошибка: " + ((d && d.err) || "сервер не ответил"); return; }
                    bgCode = d.code; bgRole = d.role || "b"; bgCount = d.count; bgSeen = 0;
                    netChatBox.style.display = "block";
                    applyNet(d);
                    netInfoEl.textContent = "Вы играете " + (bgRole === "w" ? "белыми" : "чёрными");
                    bgStartPoll();
                });
            };
            document.getElementById("nardChatSend").onclick = bgChatSend;
            netChatInput.onkeydown = function (e) { if (e.key === "Enter" || e.keyCode === 13) bgChatSend(); };

            /* --- режимы и кнопки --- */
            function setNardMode(m) {
                mode = m;
                if (bgTimer) { clearInterval(bgTimer); bgTimer = null; }
                if (aiTimer) { clearTimeout(aiTimer); aiTimer = null; }
                bgCode = null; bgRole = null; bgCount = -1; bgSeen = 0;
                if (netChatLog) netChatLog.innerHTML = "";
                NardMusicStop();
                netPanel.style.display = (m === "net") ? "block" : "none";
                netChatBox.style.display = "none";
                netInfoEl.textContent = "";
                state = startState();
                render();
            }
            modeSel.onchange = function () { setNardMode(this.value); };
            document.getElementById("nardNew").onclick = function () {
                if (mode === "net" && bgCode) {
                    nardReq("bgnew&code=" + encodeURIComponent(bgCode), function (d) {
                        if (d && d.ok) applyNet(d);
                    });
                    return;
                }
                if (aiTimer) { clearTimeout(aiTimer); aiTimer = null; }
                sel = null;
                state = startState();
                render();
            };
            passBtn.onclick = function () {
                if (mode === "net" && bgCode) {
                    nardReq("bgpass&code=" + encodeURIComponent(bgCode), function (d) {
                        if (d && d.ok) applyNet(d);
                    });
                    return;
                }
                passTurn();
            };

            function start() { if (!state) state = startState(); render(); }
            function stopAll() {
                if (bgTimer) { clearInterval(bgTimer); bgTimer = null; }
                if (aiTimer) { clearTimeout(aiTimer); aiTimer = null; }
                NardMusicStop();
            }
            return { start: start, stop: stopAll };
        })();

window.__selectGame = function (id) {
            var map = { chess: "gameChess", catch: "gameCatch", defend: "gameDefend", heritage: "gameHeritage", nards: "gameNards" };
            Object.keys(map).forEach(function (key) {
                var el = document.getElementById(map[key]);
                if (key === id) el.classList.add("active");
                else el.classList.remove("active");
            });
            document.getElementById("gamePlaceholder").style.display = "none";
            try { if (typeof NetMusicStop === "function") NetMusicStop(); } catch (e) {}
            try { if (id === "catch") Balls.start(); else if (typeof Balls !== "undefined") Balls.stop(); } catch (e) {}
            try { if (id === "defend") Defend.start(); else if (typeof Defend !== "undefined") Defend.stop(); } catch (e) {}
            try { if (id === "heritage") Heritage.start(); else if (typeof Heritage !== "undefined") Heritage.stop(); } catch (e) {}
            try { if (id === "nards") Nards.start(); else if (typeof Nards !== "undefined") Nards.stop(); } catch (e) {}
        };
    })();
    </script>



        <script type="text/javascript">
    (function () {
        "use strict";
        var box = document.getElementById("chatBox");
        var nameInput = document.getElementById("chatName");
        var msgInput = document.getElementById("chatMsg");
        var sendBtn = document.getElementById("chatSend");
        var soundChk = document.getElementById("chatSound");
        var soundStatus = document.getElementById("chatSoundStatus");
        var lastId = 0, lastSend = 0, unread = 0;
        var likes = {}, mine = {};
        var pageName = (location.pathname.match(/[^\/]+$/) || ["WebForm4.aspx"])[0];

        try { soundChk.checked = localStorage.getItem("chatSound") !== "off"; } catch (e) {}
        nameInput.value = localStorage.getItem("chatName") || "";

        /* ---------- звук (разблокировка только в жесте пользователя) ---------- */
        var audioCtx = null, audioReady = false, chatLoaded = false;
        function acCreate() {
            try {
                var AC = window.AudioContext || window.webkitAudioContext;
                if (AC && !audioCtx) audioCtx = new AC();
            } catch (e) {}
            return audioCtx;
        }
        function acUnlock() {
            var ctx = acCreate();
            if (!ctx) { updateStatus(); return; }
            if (ctx.state !== "running") { try { ctx.resume(); } catch (e) {} }
            if (ctx.state === "running") {
                if (!audioReady) {
                    /* короткий почти неслышимый буфер — «будит» звук в Safari */
                    try {
                        var len = Math.max(1, Math.floor(ctx.sampleRate * 0.05));
                        var buf = ctx.createBuffer(1, len, ctx.sampleRate);
                        var d = buf.getChannelData(0);
                        for (var i = 0; i < len; i++) d[i] = (Math.random() * 2 - 1) * 0.0005;
                        var s = ctx.createBufferSource();
                        s.buffer = buf; s.connect(ctx.destination); s.start();
                    } catch (e) {}
                }
                audioReady = true;
            }
            updateStatus();
        }
        function acGesture() {
            if (audioReady) return;
            acUnlock();
            if (!audioReady && audioCtx && audioCtx.state !== "running") {
                try { audioCtx.resume().then(function () { acUnlock(); }, function () {}); } catch (e) {}
            }
        }
        ["pointerdown", "mousedown", "touchstart", "touchend", "keydown", "click"].forEach(function (ev) {
            document.addEventListener(ev, acGesture, true);
        });

        /* ---------- встроенный звук «динь» (WAV в data-URI) ---------- */
        var MSG_SND = "data:audio/wav;base64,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AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==";
        var msgAudio = null;
        try {
            msgAudio = new Audio(MSG_SND);
            msgAudio.preload = "auto";
            msgAudio.volume = 0.5;
        } catch (e) { msgAudio = null; }
        var msgPrimed = false;
        function msgPrime() {
            if (msgPrimed || !msgAudio) return;
            try {
                msgAudio.muted = true;
                var p = msgAudio.play();
                if (p && p["catch"]) p["catch"](function () {});
                msgAudio.muted = false;
                msgAudio.currentTime = 0;
                msgPrimed = true;
            } catch (e) {}
        }
        ["pointerdown", "mousedown", "touchstart", "touchend", "keydown", "click"].forEach(function (ev) {
            document.addEventListener(ev, msgPrime, true);
        });
        function msgSound() {
            if (!soundChk.checked) return;
            if (msgAudio) {
                try {
                    msgAudio.muted = false;
                    msgAudio.currentTime = 0;
                    var p = msgAudio.play();
                    if (p && p["catch"]) p["catch"](function () { beep(); });
                    return;
                } catch (e) {}
            }
            beep();
        }
        function testBeep() {
            if (!audioCtx || audioCtx.state !== "running") return false;
            try {
                var t0 = audioCtx.currentTime;
                var seq = [[660, 0], [880, 0.16]];
                for (var i = 0; i < seq.length; i++) {
                    var o = audioCtx.createOscillator(), g = audioCtx.createGain();
                    o.type = "sine"; o.frequency.value = seq[i][0];
                    var t = t0 + seq[i][1];
                    g.gain.setValueAtTime(0.0001, t);
                    g.gain.exponentialRampToValueAtTime(0.3, t + 0.02);
                    g.gain.exponentialRampToValueAtTime(0.0001, t + 0.15);
                    o.connect(g); g.connect(audioCtx.destination);
                    o.start(t); o.stop(t + 0.17);
                }
                return true;
            } catch (e) { return false; }
        }
        function beep(kind) {
            if (!soundChk.checked) return;
            if (!audioReady) { acGesture(); if (!audioReady) return; }
            try {
                var tones = (kind === "out") ? [[520, 0, 0.09]]
                    : [[660, 0, 0.12], [880, 0.16, 0.14]];
                var t0 = audioCtx.currentTime;
                for (var i = 0; i < tones.length; i++) {
                    var o = audioCtx.createOscillator(), g = audioCtx.createGain();
                    o.type = "sine"; o.frequency.value = tones[i][0];
                    g.gain.setValueAtTime(0.0001, t0 + tones[i][1]);
                    g.gain.exponentialRampToValueAtTime(0.35, t0 + tones[i][1] + 0.02);
                    g.gain.exponentialRampToValueAtTime(0.0001, t0 + tones[i][1] + tones[i][2]);
                    o.connect(g); g.connect(audioCtx.destination);
                    o.start(t0 + tones[i][1]); o.stop(t0 + tones[i][1] + tones[i][2] + 0.02);
                }
            } catch (e) {}
        }
        /* общий доступ: звук входящих ЛС и проверка звука */
        window.chatIncomingSound = function () { msgSound(); };
        window.chatTestSound = function () { return audioReady ? testBeep() : false; };
        function updateStatus() {
            if (!soundStatus) return;
            if (!soundChk.checked) soundStatus.textContent = "звук выключен";
            else if (audioReady) soundStatus.textContent = "звук включён";
            else soundStatus.textContent = "звук включён — коснитесь страницы, чтобы активировать";
        }
        if (soundChk) soundChk.onchange = function () {
            try { localStorage.setItem("chatSound", this.checked ? "on" : "off"); } catch (e) {}
            if (this.checked) {
                acGesture();
                if (!audioReady) setTimeout(function () { if (audioReady) testBeep(); }, 350);
                else testBeep();
            }
            updateStatus();
        };
        updateStatus();

                /* ---------- бейдж на ярлыке ---------- */
        function applyBadge() {
            var bb = document.getElementById("chatBadge");
            if (bb) {
                if (unread > 0) { bb.style.display = ""; bb.textContent = unread > 99 ? "99+" : String(unread); }
                else bb.style.display = "none";
            }
            if (!navigator.setAppBadge) return;
            try {
                if (unread > 0) navigator.setAppBadge(Math.min(unread, 99));
                else navigator.clearAppBadge();
            } catch (e) {}
        }
        function syncWorker() {
            if (!navigator.serviceWorker || !navigator.serviceWorker.controller) return;
            try {
                navigator.serviceWorker.controller.postMessage({
                    lastId: lastId, name: nameInput.value,
                    url: location.href.split("#")[0],
                    clear: unread === 0
                });
            } catch (e) {}
        }
        document.addEventListener("visibilitychange", function () {
            if (!document.hidden) { unread = 0; applyBadge(); syncWorker(); }
        });
        window.addEventListener("focus", function () { unread = 0; applyBadge(); syncWorker(); });

        /* ---------- запросы ---------- */
        function chatReq(params, cb) {
            var x = new XMLHttpRequest();
            x.open("GET", pageName + "?op=" + params + "&t=" + (new Date().getTime()), true);
            x.onreadystatechange = function () {
                if (x.readyState !== 4 || x.status !== 200) return;
                var d;
                try { d = JSON.parse(x.responseText); } catch (e) { return; }
                if (cb) cb(d);
            };
            x.send();
        }

        /* ---------- лайки ---------- */
        function likeBtn(id) {
            var b = document.createElement("button");
            b.type = "button";
            b.setAttribute("data-id", id);
            b.className = "chat-like" + (mine[id] ? " mine" : "");
            b.textContent = "\uD83D\uDC4D " + (likes[id] || 0);
            b.onclick = function () {
                var act = mine[id] ? "off" : "on";
                chatReq("chatlike&id=" + id + "&act=" + act, function (d) {
                    if (d && d.ok) {
                        likes[id] = d.likes;
                        if (d.mine) mine[id] = 1; else delete mine[id];
                        b.className = "chat-like" + (d.mine ? " mine" : "");
                        b.textContent = "\uD83D\uDC4D " + d.likes;
                    }
                });
            };
            return b;
        }
        function applyLikes(str, mineStr) {
            if (str != null) {
                var parts = str.split(";");
                for (var i = 0; i < parts.length; i++) {
                    var kv = parts[i].split(":");
                    if (kv.length === 2) likes[kv[0]] = parseInt(kv[1], 10) || 0;
                }
            }
            if (mineStr != null) {
                mine = {};
                if (mineStr) {
                    var mp = mineStr.split(",");
                    for (var j = 0; j < mp.length; j++) if (mp[j]) mine[mp[j]] = 1;
                }
            }
            var btns = box.querySelectorAll(".chat-like");
            for (var k = 0; k < btns.length; k++) {
                var b = btns[k];
                var id = b.getAttribute("data-id");
                b.className = "chat-like" + (mine[id] ? " mine" : "");
                b.textContent = "\uD83D\uDC4D " + (likes[id] || 0);
            }
        }

        /* ---------- сообщения: пузыри-островки, имя в каждом, действия ---------- */
        var lastRev = 0, mySid = "", replyTarget = 0, editTarget = 0, nameTimer = null;

        function uiRow(id, cls) {
            var el = document.getElementById(id);
            if (el) return el;
            var toolbar = sendBtn.parentNode;
            el = document.createElement("div");
            el.id = id;
            el.className = cls;
            toolbar.parentNode.insertBefore(el, toolbar.nextSibling);
            return el;
        }
        function showErr(t) {
            var el = uiRow("chatErrRow", "chat-err");
            if (t) { el.textContent = t; el.style.display = "block"; }
            else { el.textContent = ""; el.style.display = "none"; }
        }
        function nameRow() {
            var el = uiRow("chatNameStatus", "chat-name-status");
            if (el.textContent === "") el.textContent = " ";
            return el;
        }
        function hideReply() {
            replyTarget = 0;
            var el = document.getElementById("chatReplyBar");
            if (el) el.parentNode.removeChild(el);
        }
        function showReply(name, txt, id) {
            replyTarget = id;
            var el = uiRow("chatReplyBar", "chat-reply-bar");
            el.textContent = "";
            var s = document.createElement("span");
            s.textContent = "\u21a9 " + name + ": " + txt;
            el.appendChild(s);
            var x = document.createElement("span");
            x.className = "chat-reply-x";
            x.textContent = " \u2715";
            x.onclick = hideReply;
            el.appendChild(x);
            try { msgInput.focus(); } catch (e) {}
        }
        function cancelEdit() {
            editTarget = 0;
            msgInput.value = "";
            msgInput.placeholder = "Сообщение...";
            sendBtn.textContent = "Отправить";
        }
        function startEdit(id, txt) {
            editTarget = id;
            hideReply();
            msgInput.value = txt;
            msgInput.placeholder = "Изменение сообщения (Enter — сохранить, Esc — отмена)";
            sendBtn.textContent = "Сохранить";
            try { msgInput.focus(); } catch (e) {}
        }
        function doDel(id) {
            chatReq("chatdel&id=" + id, function (d) {
                if (d && d.ok) poll();
                else showErr(d && d.err ? d.err : "Не удалось удалить");
            });
        }
        function addMsg(s) {
            var parts = s.split("|");
            if (parts.length === 4) parts = [parts[0], "0", parts[1], parts[2], "", "", "", "", parts[3]];
            else if (parts.length === 8) parts = [parts[0], parts[1], parts[2], parts[3], parts[4], parts[5], parts[6], "", parts[7]];
            if (parts.length < 9) return;
            var id = parseInt(parts[0], 10) || 0;
            var rev = parseInt(parts[1], 10) || 0;
            if (id > lastId) lastId = id;
            if (rev > lastRev) lastRev = rev;
            var time = parts[2], name = parts[3], sid = parts[4];
            var replyId = parseInt(parts[5], 10) || 0;
            var flags = parts[6], ph = parts[7], txt = parts[8];
            var del = flags.indexOf("del") >= 0;
            var edited = flags.indexOf("ed") >= 0;
            var prev = document.getElementById("cm" + id);
            if (prev && prev.getAttribute("data-rev") === String(rev)) return;
            if (prev) prev.parentNode.removeChild(prev);
            var own = sid && sid === mySid;

            var div = document.createElement("div");
            div.className = "chat-msg" + (own ? " own" : "");
            div.id = "cm" + id;
            div.setAttribute("data-rev", String(rev));

            var meta = document.createElement("div");
            meta.className = "chat-meta";
            var au = document.createElement("span");
            au.className = "chat-author";
            au.textContent = name;
            meta.appendChild(au);
            meta.appendChild(document.createTextNode(" \u00b7 " + time));
            div.appendChild(meta);

            if (replyId > 0) {
                var q = document.createElement("div");
                q.className = "chat-quote";
                q.textContent = "\u21a9 ответ";
                q.onclick = (function (rid) {
                    return function () {
                        var t = document.getElementById("cm" + rid);
                        if (t) t.scrollIntoView({ block: "center" });
                    };
                })(replyId);
                div.appendChild(q);
            }

            var hasPh = ph && ph.length > 0;
            var phGone = hasPh && !phMap[ph];
            if (del || phGone) {
                var body = document.createElement("div");
                body.className = "chat-text chat-text-del";
                body.textContent = del ? "Сообщение удалено" : "Фото удалено";
                div.appendChild(body);
            } else {
                if (txt && txt.length > 0) {
                    var body2 = document.createElement("div");
                    body2.className = "chat-text";
                    body2.textContent = txt;
                    div.appendChild(body2);
                }
                if (hasPh) {
                    var pim = document.createElement("img");
                    pim.className = "chat-photo";
                    pim.alt = "фото";
                    pim.src = pageName + "?op=mediaget&tok=" + ph + "&t=" + (new Date().getTime());
                    pim.onclick = (function (u) { return function () { openLightbox(u); }; })(pim.src);
                    div.appendChild(pim);
                    var ptimer = document.createElement("div");
                    ptimer.className = "chat-ph-timer";
                    schedulePhTimer(ptimer, ph);
                    div.appendChild(ptimer);
                }
            }

            if (edited && !del) {
                var mm = document.createElement("div");
                mm.className = "chat-edited";
                mm.textContent = "\u00b7 изменено";
                div.appendChild(mm);
            }

            if (!del) div.appendChild(likeBtn(id));

            var acts = document.createElement("div");
            acts.className = "chat-acts";
            function act(label, fn) {
                var sp = document.createElement("span");
                sp.className = "chat-act";
                sp.textContent = label;
                sp.onclick = fn;
                acts.appendChild(sp);
            }
            if (own) {
                if (hasPh && !del && !phGone) act("\u270e подпись", function () { startEdit(id, txt); });
                else act("\u270e изменить", function () { startEdit(id, txt); });
                act("\u2715 удалить", function () { doDel(id); });
            }
            act("\u21a9 ответить", function () { showReply(name, del ? "" : txt, id); });
            div.appendChild(acts);

            box.appendChild(div);
            box.scrollTop = box.scrollHeight;
            if (!own && !prev) {
                if (chatLoaded) msgSound();
                if (document.hidden || !document.hasFocus()) { unread++; applyBadge(); }
            }
        }
        function renderList(list) {
            if (!list || !list.length) return;
            for (var i = 0; i < list.length; i++) addMsg(list[i]);
            box.scrollTop = box.scrollHeight;
        }
        function poll() {
            chatReq("chatpoll&after=" + lastId + "&rev=" + lastRev, function (d) {
                if (!d) return;
                if (d.ok === false) return;
                if (d.sid) mySid = d.sid;
                if (typeof d.ph === "string") applyPhMap(d.ph);
                applyLikes(d.l, d.mine);
                renderList(d.m);
                chatLoaded = true;
                if (unread > 0) applyBadge();
            });
        }
        function checkNameSoon() {
            if (nameTimer) clearTimeout(nameTimer);
            nameTimer = setTimeout(function () {
                var nm = nameInput.value.trim();
                if (!nm) { nameRow().textContent = " "; return; }
                chatReq("chatcheck&name=" + encodeURIComponent(nm), function (d) {
                    if (d && d.ok) {
                        var el = nameRow();
                        if (d.st === "busy") { el.textContent = "Имя «" + nm + "» занято другим участником"; el.style.color = "#dc2626"; }
                        else if (d.st === "mine") { el.textContent = "Это ваше имя"; el.style.color = "#16a34a"; }
                        else { el.textContent = "Имя свободно"; el.style.color = "#16a34a"; }
                    }
                });
            }, 500);
        }
        function send() {
            var name = nameInput.value.trim().slice(0, 50);
            var msg = msgInput.value.trim().slice(0, 500);
            if (!name || (!msg && !phTok)) return;
            var now = new Date().getTime();
            if (now - lastSend < 1000) return;
            lastSend = now;
            localStorage.setItem("chatName", name);
            if (editTarget > 0) {
                var eid = editTarget;
                chatReq("chatedit&id=" + eid + "&text=" + encodeURIComponent(msg), function (d) {
                    if (d && d.ok) { cancelEdit(); poll(); }
                    else showErr(d && d.err ? d.err : "Не удалось сохранить");
                });
                return;
            }
            var q = "chatsend&name=" + encodeURIComponent(name) + "&text=" + encodeURIComponent(msg);
            if (replyTarget > 0) q += "&reply=" + replyTarget;
            if (phTok) q += "&ph=" + encodeURIComponent(phTok);
            chatReq(q, function (d) {
                if (d && d.ok) {
                    msgInput.value = ""; hideReply(); clearPh(); showErr(""); beep("out");
                } else {
                    showErr(d && d.err ? d.err : "Ошибка отправки");
                }
            });
        }

        /* ---------- фото в чате (жизнь 30 секунд) ---------- */
        var phTok = "";
        var phMap = {};
        var phPrev = document.getElementById("chatPhPrev");
        var phImg = document.getElementById("chatPhImg");
        var phHint = document.getElementById("chatPhHint");
        var phBtn = document.getElementById("chatPhotoBtn");
        var fileInput = document.getElementById("chatFileInput");
        function clearPh() {
            phTok = "";
            phPrev.style.display = "none";
            phImg.removeAttribute("src");
            phHint.style.display = "none";
            phHint.textContent = "";
        }
        document.getElementById("chatPhX").onclick = clearPh;
        phBtn.addEventListener("click", function () { fileInput.click(); });
        fileInput.addEventListener("change", pickPhoto);
        function phError(msg) {
            phHint.style.display = "";
            phHint.style.color = "#dc2626";
            phHint.textContent = msg;
        }
        function uploadPhoto(dataUrl, cb) {
            var x = new XMLHttpRequest();
            x.open("POST", pageName + "?op=mediaup&t=" + (new Date().getTime()), true);
            x.onreadystatechange = function () {
                if (x.readyState !== 4) return;
                var d = null;
                try { d = JSON.parse(x.responseText); } catch (e) {}
                if (d && d.ok) cb(null, d.tok);
                else cb((d && d.err) ? d.err : ("Не удалось загрузить фото (HTTP " + x.status + ")"));
            };
            x.send(dataUrl);
        }
        function pickPhoto() {
            var f = fileInput.files && fileInput.files[0];
            fileInput.value = "";
            if (!f) return;
            if (f.type !== "image/jpeg" && f.type !== "image/png") { phError("Только JPEG или PNG"); return; }
            phHint.style.display = "";
            phHint.style.color = "";
            phHint.textContent = "Готовим фото...";
            var img = new Image();
            img.onload = function () {
                try {
                    var k = Math.min(1, 900 / Math.max(img.width, img.height));
                    var c = document.createElement("canvas");
                    c.width = Math.max(1, Math.round(img.width * k));
                    c.height = Math.max(1, Math.round(img.height * k));
                    var ctx = c.getContext("2d");
                    ctx.drawImage(img, 0, 0, c.width, c.height);
                    var dataUrl = c.toDataURL("image/jpeg", 0.85);
                    if (Math.round(dataUrl.length * 0.75) > 700 * 1024) { phError("Фото больше 700 КБ — попробуйте другое"); return; }
                    uploadPhoto(dataUrl, function (err, tok) {
                        if (err) { phError(err); return; }
                        phTok = tok;
                        phImg.src = dataUrl;
                        phPrev.style.display = "";
                        phHint.style.color = "";
                        phHint.textContent = "Фото готово — добавьте подпись и нажмите «Отправить»";
                    });
                } catch (e) { phError("Не удалось обработать фото"); }
            };
            img.onerror = function () { phError("Не удалось прочитать файл"); };
            if (window.URL && URL.createObjectURL) img.src = URL.createObjectURL(f);
            else {
                var r = new FileReader();
                r.onload = function () { img.src = r.result; };
                r.readAsDataURL(f);
            }
        }
        /* карта сроков от сервера: "токен:секунды;..." */
        function applyPhMap(str) {
            phMap = {};
            if (!str) return;
            var arr = str.split(";");
            for (var i = 0; i < arr.length; i++) {
                var pair = arr[i].split(":");
                if (pair.length === 2) phMap[pair[0]] = parseInt(pair[1], 10) || 0;
            }
        }
        function schedulePhTimer(el, tok) {
            var exp = phMap[tok];
            if (!exp || exp <= 0) return;
            el.setAttribute("data-exp", String((new Date().getTime()) + exp * 1000));
            updatePhTimerText(el);
        }
        function updatePhTimerText(el) {
            var exp = parseInt(el.getAttribute("data-exp"), 10) || 0;
            var left = Math.floor((exp - (new Date().getTime())) / 1000);
            if (left <= 0) {
                var msg = el.parentNode;
                if (msg) {
                    msg.removeChild(el);
                    var imgs = msg.getElementsByTagName("img");
                    for (var i = imgs.length - 1; i >= 0; i--) if (imgs[i].className === "chat-photo") imgs[i].parentNode.removeChild(imgs[i]);
                    var gone = document.createElement("div");
                    gone.className = "chat-text chat-text-del";
                    gone.textContent = "Фото удалено";
                    msg.appendChild(gone);
                }
                return;
            }
            el.textContent = "\u23f3 удалится через " + left + " с";
        }
        function updatePhTimers() {
            var list = document.getElementsByClassName("chat-ph-timer");
            for (var i = list.length - 1; i >= 0; i--) updatePhTimerText(list[i]);
        }
        setInterval(updatePhTimers, 1000);
        /* лайтбокс */
        var lightbox = null;
        function openLightbox(src) {
            if (!lightbox) {
                lightbox = document.createElement("div");
                lightbox.id = "phLightbox";
                lightbox.appendChild(document.createElement("img"));
                lightbox.onclick = function () { lightbox.style.display = "none"; };
                document.body.appendChild(lightbox);
            }
            lightbox.getElementsByTagName("img")[0].src = src;
            lightbox.style.display = "flex";
        }
        /* ---------- кнопка «Чат» ---------- */
        var chatWrap = document.getElementById("chatWrap");
        var chatToggle = document.getElementById("chatToggle");
        var chatBadge = document.getElementById("chatBadge");
        var chatOpen = false;
        chatToggle.addEventListener("click", function () {
            chatOpen = !chatOpen;
            chatWrap.style.display = chatOpen ? "" : "none";
            if (chatOpen) {
                unread = 0;
                if (chatBadge) chatBadge.style.display = "none";
                applyBadge();
                box.scrollTop = box.scrollHeight;
            }
        });

        sendBtn.addEventListener("click", send);
        msgInput.addEventListener("keydown", function (e) {
            if (e.key === "Enter") { e.preventDefault(); send(); }
            else if (e.key === "Escape") {
                if (editTarget > 0) cancelEdit();
                if (replyTarget > 0) hideReply();
            }
        });
        nameInput.addEventListener("keyup", checkNameSoon);
        nameInput.addEventListener("change", checkNameSoon);

        if (navigator.serviceWorker) {
            try { navigator.serviceWorker.register(pageName + "?op=sw").catch(function () {}); } catch (e) {}
        }

        poll();
        setInterval(poll, 2500);
        setInterval(syncWorker, 30000);
    })();
    </script>

    <script type="text/javascript">
        (function () {
            "use strict";
            var pmPageName = (location.pathname.match(/[^\/$]+$/) || ["WebForm4.aspx"])[0];
            var pmPanel = document.getElementById("pmPanel");
            var pmBtn = document.getElementById("pmBtn");
            var pmLogin = document.getElementById("pmLogin");
            var pmChat = document.getElementById("pmChat");
            var pmInfo = document.getElementById("pmInfo");
            var pmInfoChat = document.getElementById("pmInfoChat");
            var pmBox = document.getElementById("pmBox");
            var pmMsg = document.getElementById("pmMsg");
            function pmInfoSet(t) { pmInfo.textContent = t; if (pmInfoChat) pmInfoChat.textContent = t; }
            var pmCode = null, pmRole = null, pmLast = 0, pmTimer = null, pmLastSend = 0;

            function pmReq(op, cb) {
                try {
                    var x = new XMLHttpRequest();
                    x.open("GET", pmPageName + "?op=" + op, true);
                    x.onreadystatechange = function () {
                        if (x.readyState !== 4) return;
                        var d = null;
                        try { d = JSON.parse(x.responseText); } catch (e) { }
                        if (cb) cb(d);
                    };
                    x.send();
                } catch (e) { if (cb) cb(null); }
            }
            function pmName() {
                var ni = document.getElementById("chatName");
                return ni ? ni.value.trim().slice(0, 50) : "";
            }
            function pmBeep() {
                var chk = document.getElementById("chatSound");
                if (chk && !chk.checked) return;
                try {
                    if (window.chatIncomingSound) window.chatIncomingSound();
                    else if (window.chatTestSound) window.chatTestSound();
                } catch (e) { }
            }
            function pmStopTimer() { if (pmTimer) { clearInterval(pmTimer); pmTimer = null; } }
            function pmShowLogin(msg) {
                pmChat.style.display = "none";
                pmLogin.style.display = "block";
                pmInfoSet(msg || "");
            }
            function pmShowChat() {
                pmLogin.style.display = "none";
                pmChat.style.display = "block";
                pmBox.innerHTML = "";
            }
            function pmCloseNow() {
                pmStopTimer();
                var c = pmCode;
                pmCode = null; pmRole = null; pmLast = 0;
                if (c) {
                    try {
                        var x = new XMLHttpRequest();
                        x.open("GET", pmPageName + "?op=pmclose&code=" + encodeURIComponent(c), true);
                        x.send();
                    } catch (e) { }
                }
            }
            function pmLeaveLocal(msg) {
                pmCloseNow();
                pmShowLogin(msg || "");
            }
            function pmPollOnce() {
                if (!pmCode || !pmRole) return;
                pmReq("pmpoll&code=" + encodeURIComponent(pmCode) + "&after=" + pmLast, function (d) {
                    if (!d) return;
                    if (!d.ok) { pmLeaveLocal("Собеседник покинул диалог — переписка удалена"); return; }
                    var list = d.m || [];
                    for (var i = 0; i < list.length; i++) {
                        var parts = String(list[i]).split("|");
                        if (parts.length < 4) continue;
                        var id = parseInt(parts[0], 10) || 0;
                        if (id <= pmLast) continue;
                        pmLast = id;
                        var own = parts[2] === pmName();
                        var div = document.createElement("div");
                        div.className = "pm-msg" + (own ? " own" : "");
                        var meta = document.createElement("div");
                        meta.className = "pm-meta";
                        meta.textContent = parts[2] + " \u00b7 " + parts[1];
                        var body = document.createElement("div");
                        body.className = "pm-text";
                        body.textContent = parts.slice(3).join("|");
                        div.appendChild(meta); div.appendChild(body);
                        pmBox.appendChild(div);
                        if (!own && id > 0) pmBeep();
                    }
                    pmBox.scrollTop = pmBox.scrollHeight;
                });
            }
            function pmStartPoll() { pmStopTimer(); pmTimer = setInterval(pmPollOnce, 2500); pmPollOnce(); }

            /* ---------- кнопка-переключатель режима ---------- */
            pmBtn.onclick = function () {
                var open = pmPanel.style.display !== "none";
                if (open) {
                    pmPanel.style.display = "none";
                    pmBtn.className = "";
                    pmLeaveLocal(""); /* вышли из режима — переписка удаляется */
                } else {
                    pmPanel.style.display = "block";
                    pmBtn.className = "active";
                    pmShowLogin("");
                }
            };

            /* ---------- вход в диалог ---------- */
            document.getElementById("pmCreate").onclick = function () {
                var n = pmName();
                if (!n) { pmInfoSet("Сначала укажите \u00ABВаше имя\u00BB в чате"); return; }
                pmReq("pmcreate&name=" + encodeURIComponent(n), function (d) {
                    if (!d || !d.ok) { pmInfoSet("Ошибка: " + ((d && d.err) || "сервер не ответил")); return; }
                    pmCode = d.code; pmRole = d.role || "a"; pmLast = 0;
                    pmInfoSet("Диалог " + pmCode + " — передайте этот ключ собеседнику");
                    pmShowChat();
                    pmStartPoll();
                });
            };
            document.getElementById("pmJoin").onclick = function () {
                var n = pmName();
                if (!n) { pmInfoSet("Сначала укажите \u00ABВаше имя\u00BB в чате"); return; }
                var code = (document.getElementById("pmCodeInput").value || "").trim().toUpperCase();
                if (!code) { pmInfoSet("Введите ключ диалога"); return; }
                pmReq("pmjoin&code=" + encodeURIComponent(code) + "&name=" + encodeURIComponent(n), function (d) {
                    if (!d || !d.ok) { pmInfoSet("Ошибка: " + ((d && d.err) || "сервер не ответил")); return; }
                    pmCode = d.code; pmRole = d.role || "b"; pmLast = 0;
                    pmInfoSet("Диалог " + pmCode);
                    pmShowChat();
                    pmStartPoll();
                });
            };

            /* ---------- отправка и выход ---------- */
            function pmSendMsg() {
                var t = (pmMsg.value || "").trim().slice(0, 500);
                var n = pmName();
                if (!t || !pmCode) return;
                var now = new Date().getTime();
                if (now - pmLastSend < 1000) return;
                pmLastSend = now;
                pmMsg.value = "";
                pmReq("pmsend&code=" + encodeURIComponent(pmCode) + "&name=" + encodeURIComponent(n) +
                  "&text=" + encodeURIComponent(t), function (d) {
                      if (d && d.ok === false) alert("Сервер отклонил сообщение: " + (d.err || ""));
                      pmPollOnce();
                  });
            }
            document.getElementById("pmSend").onclick = pmSendMsg;
            pmMsg.onkeydown = function (e) { if (e.key === "Enter" || e.keyCode === 13) pmSendMsg(); };
            document.getElementById("pmLeave").onclick = function () { pmLeaveLocal(""); };

            /* уход со страницы тоже считается выходом */
            window.addEventListener("beforeunload", function () {
                if (!pmCode) return;
                try {
                    var x = new XMLHttpRequest();
                    x.open("GET", pmPageName + "?op=pmclose&code=" + encodeURIComponent(pmCode), false);
                    x.send();
                } catch (e) { }
            });
            if (navigator.sendBeacon) {
                window.addEventListener("pagehide", function () {
                    if (pmCode) navigator.sendBeacon(pmPageName + "?op=pmclose&code=" + encodeURIComponent(pmCode));
                });
            }
        })();
    </script>
     <footer class="site-footer">
        <span class="site-footer-caption">Мини-игры и переписка</span>
        <a href="https://dzen.ru/id/5f572502b7204709f04ab67c?donate=true" target="_blank" rel="noopener">&#10084;&#65039; Поддержать автора на Дзене</a>
        <a href="https://ya.cc/BhGfni">Яндекс браузер для организаций</a>
    </footer>

<!-- ОПИСАНИЕ ИГРЫ: окно -->
<div class="gdesc-overlay" id="gdescOverlay">
    <div class="gdesc-window">
        <span class="gdesc-close" id="gdescClose" title="Закрыть">&#10005;</span>
            <div class="gdesc-section" id="gdesc-chess">
            <div class="gdesc-title">Шахматы</div>
            <img class="gdesc-img" src="data:image/jpeg;base64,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/wC20678X41t2+y4jEcnYbi9QKjEcBhq5g0MEk1OXO0jcP5lcdNUU3dUuqaZqt6YcdwSSwU+G1VDLNC+v44yuLTcvjsANpAvYg7Oa69oyD66rfi2/eK4agyXhWFVIqqDAIKWdoLRJFTkOAOwi67zIkMsVVWGSORl4221NIvtPSrxVFd6KoUqpmmzNMuyj8tvatxEfFC07fKHatrAfFC9a1w82vlkBFAUrVQREQEREBERAREQEREBERAREQQ/yHdhWDH5I7FnP8h3YVgx+SOxWpRKtERWBERAREQEREBERAREQEREBERAREQEREBSN6hSN6DWYP63k+NPoRMH9byfGn0Ipq5Vjh+diKm6m6OvLt+BL+9vKn+YN+65fd43BfB/Akf7W8qf5g37jl94DcFEsrnIiIjMREQEREBERAREQEREBERAREQEREBERAUM/fx/C9ClQz9/H8L0IM1ERZpEREBERAREQEREBERAREQEREFLlhVvkFZrlg1vkFJGCvMcxAertfsH74r0SQVJxCLQ94pxG4yCw0udcBova995+ReeZh9na744ryOr9mHo9L7UtHXYpQYY6FtZUxQGZ4jj17NTibAfKVl6RfcO5cXnyhbPiOE8bWiKKonjhcx7WuEXjeLI2+43Nu23nXaNBaA0lxIABLt585865a6IimmY97qpqmapifc9By0SMCpACR4p+8VONZkwrLscUmLYhFRsmeI2OkJsSSAN24XIFz0qMt+wdJ8E/eK8+4bcMjqXYNLNiTYYZ6iOklgmY18bGGRv7YA87XFt+bdusuqzTFWIlz3ZxmYeqXPSe9cDmsA47UEi/is3/BC7mnhNNTxQmWSYxsDONkIL32FtRI3k71w+avZyf4LPuhY3uGtrlzuI4nQYRBx9fURU8V7a37v/AHtHesoBpFwAQuQ4SqZr8Np5n1LWR8YInwyNDmOa5wu+x527D+C6yng5NTxQca+bi2BnGPILn2G822bVnVREURV5XiqZqmnw73J5tgrQNn7V+7tCy8bzBhuXKF1di1ayjpm75H3sO5YmUPYVvxr/ALQuQ4daQPyqytdWBjIXlj6WRodFOxw8YkHnaBfsuOgrpsxnESwuzjMw9IimbNGyWKQPje0Oa5puHAi4I81lxedNuLR32/sW7+0rp8DoW4Zg1FRsq31jIYWsbUPteRtth2bLW3W5rLmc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" alt="Шахматы">
            <div class="gdesc-sub">Возможности игры</div>
            <ul class="gdesc-list">
            <li>Три режима: против компьютера (легко, средне, сильно), за одним устройством (ходы по очереди) и через интернет по коду партии.</li>
            <li>В сетевом режиме: «Создать партию» — код появляется на экране; соперник вводит его и нажимает «Присоединиться».</li>
            <li>Переписка с соперником открывается в сетевой партии и видна только её участникам.</li>
            <li>«Музыка» — тихий эмбиент, работает в любом режиме до выключения или конца партии.</li>
            <li>Счёт побед сохраняется; кнопка «Сбросить счёт» обнуляет его. Побеждает тот, кто поставил мат.</li>
            </ul>
            <div class="gdesc-sub">Управление</div>
            <table class="gdesc-table">
            <tr><th>Действие</th><th>Что делает</th></tr>
            <tr><td>Клик по своей фигуре</td><td>Выделить (золотая рамка) и показать зелёные клетки возможных ходов</td></tr>
            <tr><td>Клик по зелёной клетке</td><td>Сделать ход</td></tr>
            <tr><td>Жёлтая рамка на клетке</td><td>Показывает последний ход</td></tr>
            <tr><td>«Отменить ход»</td><td>Отменяет последний ход</td></tr>
            <tr><td>«Новая игра»</td><td>Начинает партию заново</td></tr>
            </table>
            </div>
            <div class="gdesc-section" id="gdesc-catch">
            <div class="gdesc-title">Ловля мячей</div>
            <img class="gdesc-img" src="data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBAUEBAYFBQUGBgYHCQ4JCQgICRINDQoOFRIWFhUSFBQXGiEcFxgfGRQUHScdHyIjJSUlFhwpLCgkKyEkJST/2wBDAQYGBgkICREJCREkGBQYJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCT/wAARCAHoA4QDASIAAhEBAxEB/8QAHQABAAEFAQEBAAAAAAAAAAAAAAECAwQFBggHCf/EAFcQAAEDAgIFBQoJCwMCBAUFAQABAgMEEQUSBiExUpEHExRTcRYiMjNBUVZhktIVYnKBlLLB0eEjJzQ3Y3N0dZWhohdCsSRVCDaCk0NGVPDxJkRlhLPC/8QAGgEBAAMBAQEAAAAAAAAAAAAAAAECAwQFBv/EADIRAQACAQMDAwIEBgIDAQAAAAABEQIDEjEEEyFBUWEF8BQicZEygaGxwdEGIxZCUuH/2gAMAwEAAhEDEQA/APgmi+j1VpTjdLhNG1XTVD2saibVVVRERPWqqif38h9mqv8Aw30dVo5U1uCY9BX1lM1+aKNFyyuZfO1jldrVFau1rUXyWufIdCdJpdENJaLGYWorqaRr0ul9aORyavKl01p5lU+u0/K9o1oxhstTgFfjT6ybn3pRTrC6niklzZnIqJnWyuuiLl2JfynXjv3eG3/p+Wvn7+/7PkeimBxYrpjhuDVt+ZmqmxS5Fsqt1qtl8l0T+59ixvDNCcFq46Kn0DTE5OdSGRaeJtmOyI/Lme5MzkYqOVE2It1VD5FodjFPR6dYVila9IadlY18jl1oxtlS69l0PseL4XXyY7XYpgGl+j9HFiEbGzMnc17nIjEarbo62VURNaWd6yNSt07eGMfLSabaMaI1OhsGkGA4ZBTIszWIsbVbmRVVrkcl1S6Kn9vKh85bh0LsuWlRcy2bZq98vq859O0yqaHB+T+DBpsaoa/EZarn5HQPYiPc6R0j3I1F71t3WQ+cQ4m+nifFFWIxj/Caj0/+082orCWmxSnigdG6NqNzXuibCzRUUtfPzUSNSyK973rZkbU2ucvkRP8A71qhfxeeJ7omtkYqtuq2VNRYoMQfQSuezm5GSN5uWJ+tkrF2tcnm1It9qKiKmtC8JhZXUq67p5zewaHYnPhyVrWsRHNzNjW+ZybdtrX9RoVcxVXW23mudjTcqGL0+DRYb0iZ6QNyRXqFyN1WRcvnsc/UTrREdl6H0+OknLL8XMxFePuIn+Xo5enpJaqWCCBivmnfzbGJ5VuiIn9zqdJuTDHtFMJixStSnfBJbNzT7ujvban/AKm8UOYosSfh9VS1cD2pPTS861Xa0vdFT/g7XTHldrNLcBhwdaKGljaiNe9H5lVERupPYTWusas60Z49uPHqjpselnSz70/m9P28f15v04cnheC1GL13RaeyI1EfJK5O9ibq75ba7a/IV4jgVXhkkPPsVaeoc5sNQ1O8myqiOyr5bKqIvrK9H9In6PY3TYnHFDUsiex0lNMqZJ2tVFyO26robDTLTyt01xaGsq2Q01LTXbTUkNssDVsrkRURLqqpe9jTPU1O5jhjh+X1m/6RHvx54q3BETczM/pH+bV6GcnuM6cLKuGpCyOJUaskzrIrltqT51RO1UNPieE1WD11RQ1jUZNBa6It0W9rKi+ZUU6Tk+5TqrQJs0cVLFVRyLmajn2VjtV/UqLlTs8hz+OY9Lj+J1WIVCRsfOiIjGLqYiWsnBCmnOt3ZjKPy+j0NXHpvw+M4T+f1/rfx7VXzbJo9FqyuwySuppqaR0cC1LqbM5JeaR7mq5LplWyscqoi3sl7GpVEbGj77VXV2W+82dJjlFBDSrJRySVNJBLDHIlQjWLn5zWrcirq5xdjkvZNhqle1YWx5kul9d/OifcdTgbrFtFqzCaLpyzU1TTpO6lkfA535KVv+1yORF12WypdFspVonorV6YaSUOj9BNBFVVq5Y3zqqMRciu12RV2IvkLWJ43RVrK50FHJDNXTMmlc+oR7Uyq5bNRGIu13lVdhlaEaWt0M0vw3SJKVtZ0F2bmFkyZ+8Vtr2W22+wjzXgZOnfJ5jHJ5jseEYzzLnzMSSKaByqyRt7KqXRF1Lq1oZfJxyXYxymz18GEVVDA+gjZJJ0pzkzI5VRLZUXX3pc5TuUyPlHxbDK5MLTDW0FP0dI+kc9nTOrr3VE85e5KuVJnJpPikjsJbiaYhHExW9J5nJkcrr3RFve5W89nynxfw5LFcHq8DxStwuvjWGronrHLGuuzkVNX9zscB5GNI9JNB5NMMOkopaSNZP+mzuSdci2cqJa1tSrt2HM6W6SN0q0oxfHVgSmXEZnTcyj8/Nqqpqvqvs8x3ehXLkzRDQjuXXAW1a5alqVPTMluevfvcq7L+ctlOe2K5P1fL7IkKS3ui3/AOEX7TvNNORnSPQbR+kx6uloqmhqcnf0z3KsWdEVqOzIm2/kucFmb0dIsyXS+u/qRPsPqWnXLizTXQ1NG/gFtEuanctT0vnL80lk73Klr9pOU5XFEOE0a0dqdKdIcPwKilijqa+Rscb5lVGNcqKuuyKttRtdPOTnGeTrF4MNxhYHrUNzxTU7ldHIl0RbXRF1Ktthr9ENJm6J6VYVj7YEqlw+VsvMrJk5xUaqWvrtt8x0HKbynR8o9bhdSmFtw1uHxviyJUc7nzPR17qiW2CZy3R7Jpi8nnJri3KXiFbQ4TU0VPJRxJM9apzmorVdl1ZUXXc0WM4HW6P4vWYTiMfM1dG5WyM22XUv/Cop0vJhylM5Oa/EqpcMbiTa+BsCs6RzWREfmvdEU02mOlDdLtKsUx9adtJ8IPz8ykmfm1ytS17JfwfMTE5bpvhCjDNGKzF6NZ6SWnfLkkkZTK5UkkaxzUdl1ZVXvtl7rZTVWTmudvdL/Zc2eHY1R0jKFZqOSaahkfJE5tQjGqrlRe+RWKupU8ioavM3o/NZkvfbf1WLQO80p5HNItEtFqTSaqkoqjD6lkb1Wne5XQo9EVudFRNuZE1XOYwDA6jSHHMOwakkjZUYhKyGN0qqjGuctkva62O70r5bm6UaCpot8BMpl5qliWq6XnvzNrLkyptt5+Njh9GNIG6N6SYVjaQpULh88c/Mq/LzitW9r67dpTCc9s7uUttp9yb41yc4jT0WMLTyJUtzRT07ldG+1syJdEXVdPIOT/k6xTlGxeqwzCqmjgmpoVnc6qc5rVbmRuqyLruqGw5TuVFnKPLhb0wluGpQJKlkqedz53I7yolrWMbk15RGcnuL4hXrhrcRbWUy0yxrPzWVFejs10RfMLz2fKfVosd0frtGsZrMHxKPmqukVUe3b5LovYqKi/OdPojyP6Raa6L1WkOEPo5IaeV8K0znuSaRzURVypa2xybV85pdNtLG6Z6V4jj60raPptvyCSZ0ZZiN22S+y+w67k45aWaAaOvwdcCZiCuqZKlJlq1jsr2I21sq3ta//wCCcpz2xt5HzbLZiuXajrW+Y7jHuR/SLR/Q+k0smfR1GHVMUcy8w9yvha9Eyq9FRETwkTUq6zh1karHNul1dfb6lPpmOctLca5P00R+AmQr0WmpVq+lq66RKiouTLbXbz/8E5zlcbUuCwjCZsaxegwunexk1dMyCN0mprXPdlS9vIb/AE+5Ncb5Oaumgxfo8jKlFWKencqseqWuiXRFul08nlNHgWMtwTHcMxVI0m6DPHPzSvy58js1r+S/nOs5TuVRnKOzDWJhDMNSifM/VU87n5xUVdqJa1hM5borgarQXQLEeUDG5sHwuelhnihdOrqlytarWuRvkRdffIYGkOjdfovjdVg2JxpFVU3hImtFS10VPUqWX5za8nmnrNAsdq8U6A3EG1FNJTLEs/NWRzkW90Rdeox9OdMG6a6VVePLSNoukxsZzCSZ0bljRu2yea+wROW/4IbTQ3klx/TnAa3GcIfSOZSSrCsD3OSWRyNR1mpa3+5Nqoce6JWI/Nqcx2VU9ev7j6Fya8sTeT3B5sOXBGYjzlWtUki1SxZVyI21kat9l/8A8Hz6WdsiyuuiK+RX2vs2/eTjOVzfCXZYnySaQYZoXTaXufST4dPEydWxPcskTHWsrkVETyompV2nK4fh8mI19HQwua2SrlZCxX7Ec52VL+o72u5ZG1vJ53H/AAIxi9BioumdKVVsxyOzZMttdvP/AMHCYXiTcNxOgrkYknRJo5sma2bK/Na/kvYjCc6ncOh095M8c5O5qZmLLTSx1KLzc1O5XMVybW60Rbpq8nlNBRYctbUSwpPFA2JqvdJLmsiZkb/tRV2uQ7DlL5VG8olNQwJhDMO6JNLMqpUrLnV6JdNaJa1jkKOugp5qlZYnTRVETolayRGORFc110Wy7vmJwnKcfzcpiE4lhFThGIy0FWjWyx67sXM1yWujmr5UVNhkYPo9U423/ppqdsrnOZFFI5UdK5rEcqItrItlS11S6mNV1sFRPE6KJYYooGwNY56PWyNVLqtk8/mLtDiNHBTxw1VNJOkVSlSxY50Zrs1LLdrr+ChNzS1MJYlYj86K1zHZVaqbF13/AODpP9PcbTA/hhY4uZtm5vP39uz5l+fVtOfmnbO+d62RZZFksi7Lqq2/udd/qbXdzq4P0eC6pZZs3l89vP6thy9Tlrxt7Mfr9/cu/o8ennd+Imvb/P8AP2vw0WjOjlTpVjuH4NRyxRz1z1Y18qqjGWRVVVtr2NU6jSjkgxHRfR+oxt+LUFXBTrFnZHHLG9WSOyte3OiI5qr5UOb0U0gj0ax/D8VdT9KZSq/PCkmRXtc1zVRHeRbOXWdtpzyyx6Y6OT4QmG1Mb5UjYk09RG5I2Ne19kaxjbqqtbrXgdXjz9/f9P5uGd1xTmtCuT+s03qa+KlraWkZQsY6R87XuzK92VrWtaiqqqpXpryeVuhD6BKqupauOuSXI6Br2qx0aojmua5EVFRVQyOTvlBj0Frq+odRS1SVSRqxYpmsdE9iuVF75rkVFRypZULnKJyix6d1NDK2ilpujc657pZmvdK56NS9mtaiIiMalrecjxXz9/fP8lvzbvhXopyS4hpVgEWNMxWhpIJXytZHJHLI/LGqI96oxFs1FXav2nPaVaNVGiON1+D1k0M01GrbyQqqsejmo5FS/qVDtdAuWGPQvAIsL+DqmSWN0n5eCeNEcx7s1la9jrKiqutPnQ47S7SCLSjHK7Eo6fokdQ2NjIVkzqxrGNYl3arrZt9hE1Uff3/X+ScYy3TfDtabkCxmpihtjWFtnmja9IlZLlR7mZ0jV+XKjreT8D5o2FXLGieE92VO29j7DS/+ICCCgjplwSqXLke6NKuNI3StRvfX5vOjbtRbXv5L2PkLZUa6J10VzHZtvruRlXivv7+5Tp7/ADuZuKaP1OF00dUssFRTySPh5yFVs2RqqitVHIioveqqarKhjU1D0mofFzrImsjdK6R6LZGtbmXUiKv9jKr8RpKmKoZT00kLqio6Q9z50frs/UlmpvrtvsLNJWRU9TJJJGssckT4nNa9GLZzct0Wy/8ABS2sRNKsUwWpwfEOhVSsVyojmyRuzMkat7Oavm1LwKsIwObGVyxVFNC5XpExJnKmd6tc5ERURUTUxda2TYU1VZTzSUyQxOhip4+bRHSI9y985yrdERNrvN5BS1dLHRyUlVBJMx8jZUWOZGKio1yW1tdfwv7EWmppiy00kEk0UzHRywuVj2LtRyLZUXsUz4dHKqpw2Suhlgk5uHpD4EVUkSPM5ubWlltkcqoi3RDHrKttZV1VTlRnSJFkRqOvlu69rmVFilKyGHPSvdUQ08lO16TojLOz61blvdOcXy+QrMpqWrWPvWu3lVDZYpo5U4XTNqnSwVECzPp3PhVfycjVVFa5FRFTwVsuxbGBmbkYiKl2qq/8GxxDE6WrZV8xSvhkq50nkc+dHoipnWyIjU8r12quwi01LBpqFaqp5lJWRojHSOe9Fs1rWK5diKuxF2IZGJ4JUYRWspalY3JI1skcsTszJGL/ALkXimu2tCmjq4qWr558ayMWN8bmo9GqqOYrFstlttvsKqmrp5VpWQQuhip2q1EfIj3Ou9XKt0RPP5haam2C1mbWqtanrWxUkep2vwUvq8utDYYZiz8NhqIo1lYs2W8kMjWPREvqu5rtS3TyeRNZarq1tbV1NTkbHzy3RiLdE2fdxU2ynS7cV/ERGW6pjw2tBoJjGI4O/FYWRJC1MyNc+znJq2J/6m8U85z8rUhiWR90RubMltljrsM5Q6zDMCfhTYIXo5uXnFXstwyps2+U5Soy1ML43u1vV2Zb+c4NHLWvLucejt6jHRjHHs8+v9P83x4YbKtypSPlpaiGKtRzqeR7bNkRrlatvnRULlfUx4fDzsiOclksjU1qqpcyKiuxnEKXDaLEscqqyiwxHJTwSPVUS7lXXdddr2T1IiFFYx8yMdTVUtLPGrXRzROyuY5EtdFTWbXLz8O7sndHlDFkbiE2H1NPNS1UDkbJFK2ytv8A/kpWSR9bFQ01NPVVMqOc2OJt1VGoqqvBF4GXV4jiWMY1PjGM4nLX1c6tu57lVGtS2pqKupNWwigxDFMExaLFcFxWbD6qNjo1dG5URzVRUstl17V+ewuaT/29vj8zFoaiOvp+fjzI217Kmu901f3Otw3k3x/FMDjxmGCNtNK5WxZnd9IqJfZ5PnOVo43U8T0mqX1Esl3Plkddz3Kqa1Vewz8Q0m0pqqaioaXSOegoaTm7RQNRrlyLdvff8+eyXvYz1Jzr8nLp0pqInOL+GJJC6K6PRWva9WOaqa0VCnKnnaq+ZF1l2oqHVLpJJJM0skjpHu1a1XavE2VdpE6tppYHMflkaxjWulascKNVF7xqMRU2W1uXUp16U6e2e5Hn0Uz3RMbYaKuqY6CBZpMytsi2RNa3JR8jK6SgqqaalqYsqujlbZURyIqLwci/OKxjp2N5mpfTysyqyWN1nMcnlRUMiuxPFMbxeTFsbxSbEKp7WMzSOVUa1qIlkuurweNznubUy7nciv4VrJdVS6IiLa6rYZL5kvsbm1eUzsNxd2GLU5FeiztyZ4pGsexL+RVa5Nfl1eYtYhiKV9ZLUq1I87EbbMirdERLqtkuq2uupNanRM6XbioncteW6q8Mqi0Yqa+j6T0mlgzIjo45XKjpEVbIqavKuo1MsL4Ve2RFa9j1Y5q+RU2nQYbpj0GkpYZaSOeSiV3MPzolroqWXV5L+Sxz9TUrUukkkeiySSLI5U86mMK+b8qXwuRt7tVU2oi60PufJPoVoPDybT6YaV0EFWnOS531CK9sTGOyI1rdl1X51VT5HWaUuq6KSldG5GvhZC1qytWOLKqLdrUYioupdrl2qfbuRrENF9IOS12jGKYpS088NTI98ckzWPbeTOx7UdqVNnn2Kh0a06O6NkTEerl1sstvn3ZuimDckHKbFW0GF6Nw0VTEy7k5rmpmtVbI9jmuVNS2+1DzxRaOz19fU0sc8MUdPMsKzTLZquzKiJq8q2PT+iWEaLcnbKvGcT0vpK6pRsiLUzTxJkjcrVVqI211VWpqt2HmSj0mZRT4qxYUno8Qe9zmK5Ecl3KqKl7pey+UpnOE5T2+GWnMzbXYhhcuHVKwyuY9FYsjJI1u2RuvWi/Mpi09NLVzshharnuWyeb5zY47j7scr1qpGMia2Lmo42rfK3t+cwKPEJsPqGz08zmOat7I9UR3bZdZMLSxlRU2oqLtsqWUpUrfK6R2aSVZHLtc911X51LaubvJxLM5QpChzm7ycSFc3eTiSpLvdE+S5uPUEFZiGKNoemZlpokZme9rdTnLrSzUuhy+lejNVoljEmG1TmSK1EeyRngyMXYqHUYFpzgzsLoKTHPhKGfDGSR01RQStarmPsqtcip6jndNtK10txla3JzMMcbYYmK5FVGN2Kq+VV2r2kY35tXLnxw59dhl1WFVFJTNqJHU6scqIiMma52v1ItzDVWqlsycTYV2PVNfRspZlhSNioqZXPvqS3lcqf2JVlrVAVzd5vEu0tTDTyK+WngqW2tkkc5E7e9ci/3FoWCFLlRNHNM57IooGrsjY5Va3szKq8VLWZt/CTiLGxi0exKbDFxRtNlpEzqkj3I3PkS7sqLrdZF8nr8ymuU2q6T1TcKdh0aQxNfCynklars8kTM1mqiuVqeGt1REVeN9Srm7ycSLQrp6eWrnZBC3NLIuVrbomZfNr8pNTST0isSoidE6RudGv1Oy+RVTamzylMFQlPMybLDIrFzIyRMzVX1p5ewu4litRi9StXWytmqXp+UnXw5l3nr5XWsl/UgGMABY06JdbIl1XzGxqNH8RpoZJJIorxNzSxNnY6WJPO5iLmbby6tXlsWcIrWYditHWvYsjKedkrmptVEVF1evzes3lJUwYY2mllrcMqoaJ00kD4pHLUz84i3jczY1FVe+VyakvZVM7ScmOAUelPKDo/gmItc6jra1kczWusrmWVytv5L2t857rg5MNBIIWRM0M0cRrGoiXw6FVt2q26niXkMS3K5okl72r2p/g49+ztldTvbA9rJVb3rnJdEXsMtSfI0Ccm2hCbNDtHE7MNh90n/TjQn0P0d/psPum5oo5o4mpI5treDlVHIvrXMtzJM7lDk67RDk6wvIlbo5orTK++VJaGBua2212+QyY+T7QeaNskeiejj2PRHNc3D4VRyLsVFyml0thnhrapyyuppZp2SRTve9jHwpDbm0czWjmvzORq6lV17Lrt02jUD4qWpekL4Keapklp4XorVZGtv9q+Dd2Z1vJm8mwXIxf9OtC/RDR7+nQ+6WW6C6Bvqn0rdFtGlqGNR7ovg+HMjVuiLbLs1Lr9R0dS2V1PI2BzWSqxUY5yXRHW1KvznF6N4fBR19BPT4FVtxl0PR8QrKyN35Nia3qki6nue9G+Cq31KtkallyNuvJ3oWiXXRDR7+nQ+6YkmhOhDHWTRDRy3xsPhT/wD5OpnRVhcibbHJ6QUayzwVS07qhsTHNazIsjc10Wzm+VHJdt7alyqVyymIttoacamcYzNLncPob6G6O/06H3R3EaG+hujv9Ph90R0dXLg9FHGr4ZWzRyqki3dG1HquVb7bJZLeopw2jxemrUSoqFdTIr1s3LZ13OXXrui62qlk1bCvcnx4aT0+NZTvi4vx7p7iNDfQ7R3+nw+6T3E6G+h2jv8AT4fdMeaHSHUkD3Imd6oskrVdlVNSL5NXkXX8xD+6OV7o42rBmR1pHuY5GovOW2X1pePV6vUt47s+0r/g7i+5j+7J7idDfQ7R3+nw+6O4nQ70O0e/p8PumNL3RtuyNq3XvWyZmK1F7/Wqbba2cONa0+kKM/J1SKl01SI1H2s6+tFVL+D5/It9pPdn2lE9JEc6mP7r3cTod6HaPf0+H3R3E6H+h2j39Ph90zqJlSlIiVKq6TMqpdUVyNzd6iqmpVta6oYtdRVE2JMnbEkkTWIls6JdLOzJr8909S+XYheMply5RtmYtb7idD/Q7R7+nw+6T3E6H+h2j/8AT4vdJhoKhaWGKSNWOgqGysXnNWXPdUVEW2pPJs16ixS4TU83HFVRxvRJGvfIqtzqqJd1lTecjduu17+Qm5VXu4nQ/wBDtH/6fF7o7itD/Q/R/wDp8Xuk1VBPNUPqOZVzZGxLJC6Xwsquu3bZNqepbFrD6DFKNz0e9kkj2q1Z3Ki5V1ZVTyqiWW6LtW1vKLkXO4rRBP8A5P0f/p8XujuL0P8AQ/R7+nw+6WaHCKymnpHPclonKr3Zs3e3fZqKq315kVdXk26jeC5Gp7i9D/Q/R/8Ap8XujuL0Q9ENH/oEXum2AuRqe4zRD0Q0f+gRe6O4zRD0Q0f+gRe6bYC5Gq7jNEPRDR/6BF7o7jNEPRDR/wCgRe6bUC5Gq7jdEfRHR/6BF7o7jdEfRHAPoEXum1AuRqu43RH0RwD6BF7o7jdEfRHAPoEXum1AuS2q7jtEfRHAPoEXujuO0S9EsA+gRe6bUC5LavuO0S9EsA+gRe6O4/RL0SwD6BF7ptALktq+4/RL0SwH6BF7o7j9E/RLAfoMXum0AuS2r7kNE/RPAfoMXujuQ0T9E8B+gxe6bQDdJbWdyGifongP0GL3R3I6KeieA/QYvdNmBcptrO5HRT0UwH6DF7o7kdFPRTAvoMXumzAuS2t7kNFlt/8ApPA9ez/oItf+JHclop6KYF9Bi905jSDQzG8SxTFqmkr+apK6Wle+n55yLLzKRqzKqLZiZkfnT/cjW+srSi5Q3ulkdiNLGr4lyx949GuTMia9XfL3rldrRFW1lsLkt0ncnor6K4F9Bi90dyeivorgX0GL3TT0VLpokOIvqq2mSR1O5tJGmV2V6LMjVzarOciwqqqiolrW1Kq4U9LpvBQ4hU1FfK+dGZqeKjcyyOc5neomVbo1FciK7zXX1LkuXTdyeivorgX0GL3R3J6K+iuBfQYvdNBSRacR4g2OR0T6B00blfNLGssUSSuVWqrV756syouq3mddNd6Sl0yfLjDkq4mRvp6mPD2Mey7JOdvFI5VTUuRbW2IjUvdVUXJctz3J6K+iuBfQovdHcpor6K4F9Ci905TE6TTmjbXSQYjUywRtl6KkfNySPRXvyo9V15sqx2VGutbX5b1vw7TySWoyYjLFCrXJTNzwue1qufqlffw7KxUc1HJqsq7VVcly6juU0W9FsD+hRe6O5TRb0WwP6FF7pzU2H6fpLIymxGJII5XrE6WRjpJWLzyIjly6rJzK32q5depq3uVtLpnz9QtJJOtI9jG08clTEk8Lu9zue5NT/wDdlRHJZb3vdLLkuXQ9ymi3otgf0KL3R3KaLei2B/QovdMjCkrG4XRpiKsdXJBGlQrLZVlypnVLarXuZQuTdLXdyui/otgf0KL3R3K6L+i2B/QovdNiBcm6Wu7ldF/RbA/oUXujuV0X9FsD+hRe6bEC5N0+7Xdy2i/ovgn0KL3R3LaL+i+CfQovdNiBZun3a7uW0X9F8E+hRe6O5bRf0XwT6FF7psQRZun3a7uW0X9F8E+hRe6O5bRf0XwT6FF7psQE7p92u7ltF/RfBPoUXujuW0Y9F8E+hRe6bEA3T7td3LaMei+CfQovdHctox6L4J9Ci902IBun3a7uW0Y9F8E+hRe6O5bRj0XwT6FF7psQDdPu13ctox6L4J9Ci90dy2jHovgn0KL3TYgG7L3a7uW0Y9F8E+hRe6O5bRj0XwT6FF7psQDfl7td3LaMei+CfQovdHctox6L4J9Ci902IBvy92u7ltGPRfBPoUXujuW0Y9F8E+hRe6bEA35e7Xdyui/ovgn0KL3R3K6L+i2B/QovdNiAb8vdru5XRf0WwP6FF7o7ldF/RbA/oUXumxAN0+7W9ymi3otgf0KL3R3KaLeiuB/QovdNkAbp92t7k9FfRXAvoMXukO0Q0Tf4WieAr20MXumzAtG6fdqk0O0Sat00RwBF86UEXulXcjop6KYF9Bi90zaiOof4idsXeOTXHm75bWXb5Nery3K42yN5znJEfd122bbKltnr8uv1k2XLVrozoY2VIXaNaOJIuxi0kKOX5stzLi0I0QmbdNFsCum1FoIvdNFXwzrTYtGmCTzSSVEitqUjYrrqqZFai98qJbwk2fMtuzpUVZZFTZr/AORcly0FbotoTQxukn0a0eijbqc+Siha1F7VaGaJaISMa9mimj7muS6ObQxKip50XKU4jPDS41HNiKPbTwxXgesbnsSVVVHKtkWzkajUS/kVbGNDBPWYZjNNhMr6SKdjkoZnMcxI5HsXMrUVLo1H2VFt5VtsOidGY09/n/H6fr/++x5Zi6HaJpt0RwFO2gi90juP0S9EsA+gRe6aSfC8biigXBaR2Cxwxo6Wnjnjck0iSQ3VbXzJzaSprsqra+tUMKhp9PJ6OCXpMzHSQxualTLFnZOrWK50qIiXh8P8mnfIvm1W57lDqO47RH0SwD6BF7o7jtEfRHAPoEXumkSj0ze+jYyqfFGnNLWPmmie57kmZnSKyd6xzM9r2VES1kVbpkYNT6V0OI0sdZKlbQuitUPnla57HZ5Vu1Ust8vMpbKqeFrRU1rkbNdDdEU26I4An/8AQi90dxuiPojo/wDQIvdOUp9HtM6NuIczWRxy4m7pskkFRZYJ8sl4+/vqX8g27Ut+TVfKZsdJpwte2Wqqc9CjnNdT0s0bJnNSR6tcj3IiIqorLpfU1ttqrdcjfdxmiPoho/8AQIvdKm6FaHXs/RHAW+S/wfF7po4ItJcTwjG6Z0zke6ZaCjlm7zNDnXPUKiIi3yvVqW283dNtzI0NwTFsGkmixFY3RQ08VJTvZKr88cckytWyqqouR8bVvrVWi5G8/wBP9Dl/+VMA/p8Puj/T7Q70TwD+nw+6b2JFSNqLtsVKiKioqXQXI5Ch0f5N8TqX01FguitTOxFV0cVJA5yInqRpsP8AT7Q70TwD+nw+6cfVYVJiL/gt1FiU6YbHNC1YKSK6vzuZEr3SpZV5prLK3X3yrdLofRsNimhw6liqXK6dkTGyKq3u5GpfX5ddxcjU/wCn2h3ongH9Ph90f6faGr/8p6P/ANPh902uK1MlHh81RFl5xiXajmPcirfYqMRXcEW22xo+T+sq6nBUjrKVaSSJVRIXI/M1FVVurlaiLf4t7Ja632LkcppN/wCHLQTSXFFxBKKTDXOYjXRUDuZjcqX77KmpF2Jq8wPqIJ35e4/MUlV8iqZmCUkVfjFFST5uammax+VbKrfLZfId05mFVsVXR01LhDI0w5apzqHKrI0WzURznK512q5FvdFRU8tze0sHkPW3K7omutf+vb9Rx75StZZO9k4HgXkPW/K5okv/APIN+o494JsQrljEz5VylldNZuv4DprN1/AxiCNkIuWV02Pdk4DprN2TgYoHbguWV01m5JwHTY9yTgYoHbguWV01m5JwLTpKd635uVF9SFoDtwjdKu9PuzDNT7sxQQO3BuXL0+7MM1PuzFsDtwbpXM1PuzDNT7sxbsLDtwblzNT7swzU+7MWwO3BuXM1PuzDNT7sxbsLDtwblzNT7swvT7sxbsLDtwblzNT7swvT7sxbA7cG5cvT7swvT7sxQB24N0q70+7ML0+7MUAduE3Ku9PuzC9PuzFAHbguVd6fdmJvT7sxbJGyC1d6fdmF6fdmKARsgtXen3Zh/wBPuzFAGyC1f/T7sw/6fdmKCRsgtV+Q3Zh+Q3ZikDZBar8huyi0G7KUgjZBaq0G7KLQbspAGyC1VoN2UWg3ZSkkbILTaDdlFoN2UgDbBabQbsoywbsxGokbYLMsG7KMsG7KARthNmWDdlGWDdlBI2loywbsoyQbspIG0syQ7soyQ7soA2lmSHdlGSHdlAG0syQ7soyQ7soA2lmSHdlGSHdlAG0syQ7soyQ7soA2lmSHdlGSHdlAG0tGSHdlGWDdlJA2loyQ7spOSHdlAIpKMkO7KMsG7KSBQjLBuyjLBuykkCkmWDdlGWDdlAFFGWDdlGWDdlAFFGWDdlGWDdlAIpNGWDdlGWDdlBAopOWDdlGWDdlIApO1OWDdmGWDdlIJFG2C0G7KLQbspAFJ2wm0G7KLQbspAINsJtBuSl1tRGxLNjeidhZANsLj5YnrmVkiL501FH5BdatmUpANsKrQbswtBuzEAGyE2g3ZhaDdmIANkJtBuzC0G7MQQDZCq0G7MSx0DFukcir60KSAbYZHS27r+A6W3cfwLABthf6WzcfwJ6W3dfwMcA2wv9Lbuv4E9KbuP4GOSm1CaRthdjr4ZUVY1VyItlVPODU4P+jyfvXfYC04xDKJfnNBPLSzRzwSOiljcj2Patla5NioZlVjuJ1tO6mqKtz4XqiuYjGNRyot0vlRL2XWWMOon4jXQ0kb2sWV1s7/AAWIiKquX1IiKvzG/Zo3RVdNSvpY6xjauzYKp80b251crWJLE1t4kerVRq3X57Kayu2XIh+t3RP+YN+q493psQ8IciCKnK7omioqKmINui+TvXHvBPBTsHqrkAAKliLEgCASCbEWBICEAkgACSAAAAAAAAAAACQIl1RE2qCpmp7e1BY4yflh0BpppYZtKsPY+KRYnoqSd69FsqKuW176jsU75qOTWi+U+Gy6NY8vIXpThSYRiC19RjNTNFSpC7nZGLVtcjmt2qitRVv5jJXDdNJeUuqmrazSGkjjr2vo3wU0stC+hSPxbnJKkTEXXfMxX5taKEPtKoqbUVO1Ccq7LLwPOOgq6a4rhGA12jb9KX4j8H1/TazEqhz6GZLPSnbHncrVej7eS6KnfFylwHTWfRmRiVGmfOzVOGsrKSeCpie1/O/l5GSrK5yplvmyZWWsqIgHorK5NqLwGVdllv2HwWowrTjR7E6uLAKLH62On0qb0JlXUTyRvplpVajnvcqqsKSKiqqra6ecpp8F00w6mio8dfphimCw45XJiEmHOkbWVLObZzMjUaqP5hX51sxbIQPviNXdXgLKm1F1nwx1DpazTeWaWk0ofokmK0TnwNdL0hWJSojFXWqrE2TxqN2rtvrMzk5TTFeUGKrxHD9IqGiq6as6dBWrPJTxzNkTmka+R7kVbbHMaxqotkRbAfaLKttS6/ULKuxFPhGnGHcodfiemsOFMxqnw2KvpqynkgdJnq+9iYkMCIuqNFzverfMiec67lgodJquq0fn0b+EucoX1NZI2kc9GSujY17I5MupUerXNRF2qoS+k5V8y8BlXzLwPPVTFyiouPYymG6SSz1tZhWI09AjpUSNqzSOfTt12ajWc219tSXW5luwblLpMTmatRiNVXO0moajn3tmWjSN1O50iIjVT/p2PVGqiau9S+sFvvWVfMvAKltqKh8DoqXlOgrcP5qDEn18uP4pHJM/nUpIYpI2NjmVHKv5Fqq9zEXypZDtOTLD9N8P0dw6lnqYVjhr6ttY7Go5n1k0STrkdGuayXYl0zIqa0tqIH0my+ZeAyuTa13A8/6OYdyjzyaL1GJMxynpKOtraZ1M5ZOclYrJn9In13y5ljYxF1ar+VCwuHYno/o5ybJiMumCV2KVMrsXpoq2oWrkVsDrsa1zrt1a8rbL5U12FD0PZfMur1Cy7Tz1A/lGwBMBrmU+lLoo4sU5iKSkkrpWROkb0aOoZmTvrIuty3ah9C5OH6VVWlOP12klDV0PSaHDXtgcrlp45uaXnmxXVU1Ote3l2ih9DsCQAABFhYWJBAWAASAEkBYABIAAAAAAAAAAAAAAAAAAAAAAAAACEliCQBAJICQABIACAAASiwsSAIABCQWBIEWAJCbQCQC0AAAAAAABYAAAFgABIBaLCxJALLEptQglNqEoa7B/0eT9677AMH/R5P3rvsBfLlhHD86qCtkw6shq4Uar4nZka9LtcmxUX1Kiqi9pve6algp6VtKlevQ9dNTSrGkML7qqOc5qZpcqqqtzIluKLoKSlmrqmOmp2Z5ZFs1LoiefWq6kRERVVV2Ihnx6PTzSNjgr8InleuVkUdcxXvXyI1PKq+RCzV0vIh+t3RO6qq/CDda+XvXHvFNiHg7kQ/W7on/MG/Vce8U2IFMgABUsLAALEWJAsRYEgkQCRYCASRYACSAAJIAAkAQCQBAJIVbACFajmq1URUVLKhebSyOS6qjfUpPQ37zeBXdCaazBsFw/R7DIMLwqljpKKnRWxQsVVaxFVVW11VdqqZpe6G/ebwHQ37zeA3QUskl3ob95o6JJvNG6CloWLvRJN5o6JJvNG6CloF3okm80noj95pG6Clkku9Ek3mjoj95o3QUtAu9EfvNHRJN5o3QUtWMGvwPDsTrcPrqykjmqcNldNSSOVbwvc3KrksvlRba7mz6JJvNHRZN5o3QUtElzosm80dFfvNG6ClsFzor95o6LJvNI3QUthC70WTeaOiybzRugpbBc6LJvNHRZN5ouE0tgudFk3mjo0m80i4Fskr6NJvNHRpN5ouBQCvo0m80dGk3mi4FAK+jSbzR0aTeaLgUAr6NJvNHRpN5ouBQCvo0m80dGk3mi4FAK+jSbzR0aTeaLgUAr6NJvNHRpN5ouBQCvo0m80dGk3mi4FAK+jSbzR0aTeaLgUAr6NJvNHRpN5ouBQCvo0m80dGk3mi4FAK+jSbzR0aTeaLgUAr6NJvNHRpN5pFwlQQXOjSbzB0aTeaLFsFzo0m80dGfvNFlrYLnRpN5o6LJvNFptbBc6LJvNHRZN5ostbBX0WTeaT0WTeaLTa2CXxPiS7rKnnQgFosLEgJQCQBAJBBaASQEgJIAkgkgCSCSAJIJARaASCS0WFiQBBKbQPKBrsH/R5P3rvsAwf9Hk/eu+wF8uWMcPz30bexmN03OPaxrkkju5URLuie1LqupLq5E1+c+mVGK0NVRMZJo/NSVbqqGpmrLRRQtySsctk5xysjYxr0yd9dzrpbYfIClGRoupjL+pEJptTveRVyP5YdFnJsdiSKnZlee708FDwdyIfrd0T/mDfquPeKbECmZYWJAUQLEgkQCSABBIAgEgCASAIBIAgEgCASAIBIAgR6540XzkqRF+kR9v2ETwlnySMiY6SRzWMaiq5zlsiJ51UsOxGiY7K6rp2uu5tlkbe6JdU2+RFS/aMSo0xHD6qic9Y0qInxK9EurcyKl9faaWl0KpaSOeOOpmVJop43K5EVbytjRzlXyreO/a5TKKWbtmIUckfOMq4HMy5sySIqWva977L6i+c1VaEU0ysSCqmpokhSJ7GJfnLOVyq6667qt1vf5jpRIAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABTIl43IvmUwmLdEM5/gO7FMCPwU7C0EKwASkABCQAAsAALAACwAAsAALAACwAAsAAAJtBKbUJQ1uD/o8n7132AYP+jyfvV+wFsuWccPz10egiqcew6CdjXxSVDGua7Y5L7F7dh0uC4bjeIMiqK+mw7oj1RJaZ1LBHK9q3bZLMTIt9TczmqqpqucWhuqTS7FqKmbTxPpnMbks6Sna9/euzNu5da2VbpcOim85D0cnK5okjvCSvai9uR1z3mmxDwdyIqq8ruiiqt1XEGqq+fvXHvFNiBnnCSCQFKRYEgCLAkBCASQSAJIFgABYEEgWBBIFgAAAAAgRePj7fsJIj8fH2/YRPCV7E8QgwmgqK6qdlgp43SvVPMiXPj9Ty9V6zvWmwWlSG/eJLM7Nb12S1z6Nyi/+Sca/hHnmSZzmRvcxud6NVWt3ltqQ+l/4/wDTun6jSz1NbG6mvunF1etnhlEYy+o/69Yt/wBmoP8A3Xj/AF5xf/s1B/7rz4Nh/dDHUUU9Q2sfHLIiSse9FRrV23b/ALfOnmsfWsNbofJhdJDXSNZVzQMSeVqORYHJNrVNSor3MXbZURG+dT0dLpeizw3/AIfKPNVMTfvfPDHLU1Ymt8N//rzi3/ZqD/3XlcPL1iSStWXBaN0d++Rkzkcqeq6WObXAtF1ooHTYq+gqamlbOxJJOdaxzkXU5EYlkRUTy3W67LHPYvBRU2IyxYdULU0rcuSVf9y5UzeRP91/IdGn9N6DUmcY0v7/AN7pSdbVx87nqHA8YpsfwqmxOkV3M1LEe1HbU86L60W6GcchyT/+Q8K+Q/8A/wBHHXnwnV6UaWvnp48RMx/V6unluxiZAAc64AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAh/gO7FMCLwU7DPf4DuxTAi8FOwtAuAAkAAAAAAixIAiwsSAIBICUCxICECxIAAAAAAFgm0BNoGtwf9Hk/er9gGD/o8n71fsBbLlSOH5zgkWFuunb8iCfnc0T/mDfqOPeKJqQ8H8iKfnc0T/mDfqOPeKbEIY6nIAAzCCQBFgSAIBIAgEkAASQABJAAEkAAAAAJAgiPx8fb9hKkR+Pj7fsAqxjDIcYwypw+oRViqI3RvttsqHxap5EMbjne2CvopIkXvXPRzXKnrREXWfdRZDt6L6nr9HExpT4lnq6GGp/E+C/6J6Q//AFWH8X+6P9E9If8A6rD+L/dPvVkFkO7/AMk6v4/Zl+C03wX/AET0hT/91h/F/ulcPIjjz5WpJXULGKutyZ3KidlkPu9kFkE/8k6z3j9j8Hptbo5gsOj2DUuGU6uWOnZkRXbXLtVV7VVVNkAeFnnOeU5Zcy6oioqAAFUgAAApc62zWq6kQZXLtfwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BBkXfdwQCoFORd93BCFRzUui5k81tYFYCLdLgAAAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAAE2glNoGswf9Hk/er9gGD/o8n71fsBOXKscPzpJJBW3bTtuRL9beif8AMG/Uce8E2IeEORJPzt6KfzBv1XHu9NiCGGryAAlmAAAAAAAAAAAAAAAAAAAAAAAAFLPHx/K+wqIZ4+P5X2AZoAM0gAAAAAAAAAAABQLar+Vb85cLa+Ob85cAAAAAAAAAAAAAAAAAAHzPlPxF+K6TYJovQ4xW0jmwVmJV7cOrHQTMhjhVI8zmLdGukc219uVSYix9MB8FwnlpxfBMA0fp5GYfWOiwjDKmo6fWPStxN1QuVejNsvOObtVVVda21bTaUHLpXNxbFo8VpMMp6GkixR8L0lVHudSSZUavfLdXX8qM16kzE7JRb7MD4o/ln0rosNlZiGE4RHikeIto3xwLNLlRaJKnVGlnucl8rram63LqQ3uNcrGIYVoRofpK3DqOX4ZSKatjzutDBzKyyujXyq1rVVL+RBtkt9OB8Vl5dMYlpayalwugy/CyUdIt5JXvp3Uzp45Fib3znOajbo3U1HZl1IV0nLpij4MOWrwaKKXEfgiSnVkcropI6qyTKklst2OXK1FXWthtkt9nB8FqOXGbSDAK+bE8Jhgwrn6ZkrqesVtTSNdU82rVSN/OJKiJmatmorkVtl2r9B5IMWnxXR6vbVUMtDNSYnUUz4pql1RNdFR15HuVbv77WiakXUiIiCcaLdyACqQAAAAAAAAAAAAAAAFuFe8aXC1B4CF0AAAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAASm0glNoGswf9Hk/er9gGD/o8n71fsBOXKscPzrsSgJRCjudtyJ/ra0U/mDfqOPdybEPCPIn+trRT+Pb9Vx7uTYhMMNbkABLIAAAAAAAAAAAAAAAAAAAAAAAAIZ4+P5X2EkM8fH8r7AM0AGaQAAAAAAAAAAAoCgW18c35y4W18c35yqR6RsVy67eQCoFiaRaeJ009RFDGxMznOsjWp61VTEpsZw+tmbBTYxQzyuvZkcrHOX5kUmvlDZAtZZLqnPJq+KhOSXrU9kV8i4C3kl61PZGSXrU9kV8i4C3kl61PZGSXrU9kV8i4C05ZIkzOcj2+XVZULomEgAIAtdDpufkn6PFz0jEjfJkTM5qbEVdqprXUXQBiphVAjqdyUVLmpUtAvNNvEnmbq735i03AMIbJLK3C6FJJVR0jkp2XeqLmRVW2vXr1+UzwBjOwuhdMs7qKmWVVVVesTcyqrcqre19aauzUSuHUboY4FpKdYom5Y2LG3KxMqtsiWsiWVU7FsZAAxW4Th7XpI2hpUe3Y5IW3Tvcu227q7NWwr6BScxFT9Gg5mJWrHHzaZWK3wbJsS3ktsL4AxPgjDs8r+gUmaZ7ZZF5lt3vRbo5dWtUXYqmRDTw0+fmoo4+ccr35GomZy7VW21fWVgAAAAAAAAAAAAAAAAAAALUHgIXS1B4CF0AAAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAASm0glNoGswf9Hk/er9gGD/AKPJ+9X7ATlyrHD87bAAq7nbcif62tFP49v1XHu5NiHhLkT/AFtaKfzBv1HHu1NiCGGtyAAlkAAAAAAAAAAAAAAAAAAAAAAAAEM8fH8r7CSGePj+V9gGaADNIAAAAAAAAAAAUBQLa+Ob84qfEuC+Ob85cVLpZdhMTU2NNpjhtTi2jdbR0kTJp5GtVkb3I1H2e11rrqTYanmMXxPFsKdLo6zD4aStdUyTuqYnqqc1I3UjdetXpwOr5i2pr5Gp5kXYOZXrZOJMTCsw51ujFayrdLHUxQrncrpolc2Woa6VrlR6+SzUVqWVdvk2FMeBaRtROcxpJGtRG82jnNzp3l7utdFXK7Wmy/rU6TmV62TiOZXrZOJ0/i8/Wv2V7cOd+BtJHTTP+GI4mPcqtY3M6yatV12ak/v6yafBNImT08k+N52Nka+RjUsioiNSyataal1LtzKurUdDzK9bJxHMr1snEfisuPH7QbIaR2D41JiLppMVd0XnlckDFVqpHmuiX8/k81rJ5zCpMJ0qSkicuJxxyPhVsjJnK9WOVjUzIqJtujl8yX1XOo5letk4jmV62TiI6rKIqo/Y2Qoe1zKTK92Z6NRFXzqXyhIURUVznOtszKVnNMrgAKpAAABSsrEdlV7Ud5r6yoAAAAAAAAAAAAAAAAAAAAAAAAAAALUHgIXS1B4CF0AAAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAASm0glNoGswf9Hk/er9gGD/AKPJ+9X7ATlyrHD87QQCtO13HImv52tFP5g36rj3amxDwjyJL+drRT+YN+q493JsQljq8gADIAAAAAAAAAAAAAAAAAAAAAAAAIZ4+P5X2EkM8fH8r7AM0AGaQAAAAAAAAAAAoCgW18c35y4W18c35y4q2S6gAWFq231NVU846Wm4vEttlFwvgsdLTcXiOlpuLxG2S4XwWOlpuLxHS03F4jbJcL4LHS03F4jpabi8RtkuF8Fjpabi8R0tNxeI2yXC+Cx0tNxeI6Wm4vEbZLhfCljpabi8R0tNxeI2yXDUVNGqx1sS4a6WoldIsc2Rip33grmVbpbV2WMXSWl0klrp1wiaVtPPRdH1SNbzUiq9edbf/ciI1v8A6kX/AGqdD0tNxeI6Wm4vEbZLhyi4tpVLFnoqWOfmpJIfFpllytXv1crktdyo2yeVrtewyFxTS6SRkvwMyGnc1yuja9j5Wuytyol3Illdmuu1NWrynRdLTcXiOlpuLxJqfYuGijrNKnYdhn/Q06VUiO6Wr7WjRJG2smba5mb1Iu3ZZbOL12lceISsw6ka+lSeNGyPjZqZldmt3+tL5da22qdJ0tNxeJHS03F4kbZ9i4aHB8T0irqyllnpYW4bM1yukY3vkVFVrV1uRcjrZ72uiOaltqp0xY6Wm4vEdLTcXiNslwvgsdLTcXiOlpuLxG2S4XwWOlpuLxHS03F4jbJcL4LHS03F4jpabi8RtkuF8Fjpabi8R0tNxeI2yXC+Cx0tNxeI6Wm4vEbZLhfBY6Wm4vEdLTcXiNslwvgssqmuVEVFbfyl4iYpNrUHgIXS1B4CF0gAAAAAAAAAAAAAEP8AAd2KYMfgp2Gc/wAB3Ypgx+CnYWxRKsAFgAAAAAAAAAAAAAAAAAAAAAAAAJTaQSm0DWYP+jyfvV+wDB/0eT96v2AnLlWOH52ApuTcOu3b8iX629FP5g36rj3emxDwfyJL+dvRT+YN+o494JsQiWWpyAAMwAAAAAAAAAAAAAAAAAAAAAAAAhnj4/lfYSQzx8fyvsAzQAZpAAAAAAAAAAACgKBbXxzfnJn8S/sIXxzfnJn8S/sJjlCzAxqtVVRFW9i7kbut4FFN4C9pdLZcohTkbut4DI3dbwKj5zQ8oOJdPxOWoRlS+lrXUr8CpaV61dLAkyMSpcqXdIitVH2a2yo5LLqUjyPomRu63gMjd1vA+Q0/LZiVZV1c1No/OsFNg/wotPM9I8yIxHqiPyqqpZVRFy63JZbbTo9KMYrsb0JxNVpmwPp6qKGripKhZlSL8m6RLo1qouVy3S2zX5bEZzOMTLPW1O3p5Z1dRbu0axyXRGqnnQZG7reBx/JuyNsOMuoWOZg78QctAllRvN5W5lYi/wC3Nf8AudkRhlui0aGr3cIzrlTkbupwMV6I17kTyKZhhy+Md2mmDTJSADRUAAAAAAAAANTpbiFRhWiuNYhSX6TS0FRPFbfbG5U/uiAclpHyrSw4nUYTothcWK1FI9YqqsqJlipIJE2xoqIrpHp5Ualk2KtzW03KzpDhT+d0i0eo56BNctRg8z3yQN8rliel3onlyrf1Kc3o1SRUOj2HQQLmYlOxyv8AK9zmo5zl86qqqqr6zZ3trTyG8aMV55fI6v1/WjVnZEbY9H1+gr6XFaGCvoaiOppaiNssM0a3bIxUuiopfPnXIpI6LCcewxn6Jh+MSx0yeRjHsZI5iepHPdq9Z9FMH1ennGeEZx6xf7hXC1HSIi602lBcp/GfMpE8LwyMjd1vAZG7reBUfO9LdOcewfTiHA6GlgdRSQQSc9IxdczlnywZr2asqxsY1ypZq32q5qGUeV30LI3dbwGRu63gfI5+V/FcSxbBJsPw9abBqtyK1rrLU1y882JzY0VtkyOzK5NuVquRUMiLl1WXDY6xui1W6SVkrmUyTflE5uOORXP7yzWK2RVa7yozZdUQmpH1RWMTXlbwGRi/7W8Dk8TxVMZwWkq5o2No0xF0VU2KRZW82yRzO+VETVdqXS2pdWu1zDwbFMSbNRYLhSQor+lVirUNcqR0yKrYUttTNIqW+Kx1jgjrJnqp6bb6Xd/49vm+fDfs/wDV3Ldxkbut4DI3dbwPlOE8pOkdZX6KwTsokdiMFO+eBtM9HVKySSsldGubvEhbGxyot9T9dtR9XO6bhgx6hqNVFRLXQy02GLVf7exTKTYTlxBC1B4CF0tQeAhdKLAAAAAAAAAAAAACH+A7sUwY/BTsM5/gO7FMGPwU7C2KJVgAsAAAAAAAAAAAAAAAAAAAAAAAABKbSCU2gazB/wBHk/er9gGD/o8n71fsBOXKscPzouTcpuLlnRbueRFfzuaJ/wAwb9Rx7xTYh4N5EV/O5on/ADBv1HHvJNiFZ5UzAAQoAAAAAAAAAAAAAAAAAAAAAAAAEM8fH8r7CSGePj+V9gGaADNIAAAAAAAAAAAUBQLa+Ob85M/iX9hC+Ob85M/iX9hMcoY8MrWIrXatdy7z8e9/YxAazjEqWy+fj3v7DpEe9/YxANkG5l8/Hvf2HPx739jEA2QbmXz8e9/Yc/Hvf2MQDZBuZfPx739jGe7M5V863KQTGNImbEJUgEggUACUIUACbkAATcoljZNG+KVjXxvarXNdsc1UsqL2oVAD4dX6O4vydudQS4dXYlgEaqlFX0cSzvgi8kUzG98it2I9EVFRE2KY9LiWJY+/oujOCYjX1LtSTVNNJTUsPxpJJETUnmaiquw+8otlui2UlVV21VXtUvGplEVDydT6N02pq92Yn9PT7/m0GhGisehujsOGJOtVUK99RVVKpZaid63e+3kS+pE8iIhvgCj1YivEJuVRPRj0VdhQAll8/Hvf2LdTzFVTy08quWOVisdlc5q2VLLZUsqdqLcsArshO5Vh1NQYRQQUFBEynpadiRxRMRbNankMnn497+xiAbINzL6RHvf2LbUpWzvqGxxpM9qNfIjO+c1L2RV2qiXW3apYA2QbmX0iPe/sOfj3v7GIBsg3Lk8iPVLbEQzU2GuXYpsU2Fc4qlsVqDwELpag8BC6ZrAAAAAAAAAAAAACH+A7sUwY/BTsM5/gO7FMGPwU7C2KJVgAsAAAAAAAAAAAAAAAAAAAAAAAABKbSCU2gazB/wBHk/er9gGD/o8n71fsBOXKscPzlABo2t3HIgv53dE/5g36jj3omxDwXyIfrd0T/mDfqOPeibEKZcq5AAKqgAAAAAAAAAAAAAAAAAAAAAAABDPHx/K+wkhnj4/lfYBmgAzSAAAAAAAAAAAFAUC2vjm/OTUeJf2EL45vzk1HiX9hMcoYNwQDdmm4IAC5JAAXJIAE3BAAkEACQQAJBAAkXIAEkXAAki4AEi5AAkEGPiGI0WEUUtdiFXBSUsKZpJ53oxjE9aqBkg4dvLVoG6VGrjjmRqtkqH0c7YP/AHFZlt67nZ0tTBW08dTSzxTwStR8csT0cx7V2KipqVATFLoIAEggATcEAAuxTZJsNauw2SbDPUWxWoPAQulqDwELpmuAAAAAAAAAAAAAIf4DuxTBj8FOwzn+A7sUwY/BTsLYolWACwAAAAAAAAAAAAAAAAAAAAAAAAEptIJTaBrMH/R5P3q/YBg/6PJ+9X7ATlyrHD85QSDVs7fkQ/W7on/MG/Uce9E2IeDORD9bmif8wb9Rx7zTYhnlypkAAqgAAAAAAAAAAAAAAAAAAAAAAAAIZ4+P5X2EkM8fH8r7AM0AGaQAAAAAAAAAAAoCgW18c35yajxL+whfHN+cmo8S/sJjlDAABuyBcAALgABcAAAAAAAAAAAAAAAXAAC4AAXAABVPi2mlWulunVfT1f5TDNHpGU9PTO1sfVKxHyTOTY5Wo5rW32a12qfaT4tppSLolp1XVFX+TwzSGRlRT1LtUbKpGIx8Ll2NVyNa5t9utNqGmjW+Nzfp9u+LSqq5FaqqqLqsuwyOTasdozpm3AKdcuEYzBNUQ0yeBTVUdnPyJ/ta9qqqomq7b+Ux1RWtVypZqJe67DI5NqN2k2mbdIKdM2EYPBNTw1KeBU1MlmvyL/uaxiKiqmq7reQ6+qrZ55dvVVs8vsAAOB5YAAAuABC7DZpsNYuw2abDPUXwWoPAQulqDwELpmuAAAAAAAAAAAAAIf4DuxTBj8FOwzn+A7sUwY/BTsLYolWACwAAAAAAAAAAAAAAAAAAAAAAAAEptIJTaBrMH/R5P3q/YBg/6PJ+9X7ATlyrHD86MosVWFjZq7XkRT87mif8wb9Rx7yTYh4O5Ev1t6J/zBv1HHvFNiGefKuQACiAAAAAAAAAAAAAAAAAAAAAAAAAhnj4/lfYSQzx8fyvsAzQAZpAAAAAAAAAAACgKBbXxzfnFR4h/YF8c35xUeIf2ExyhgXAHznQyLgD5wFwB84C4A+cBcAfOAuAAAAAAAALj5wAFx84AC4+cABcfOABj1+H0eLUctFiFLBV0szcskM7Eex6eZUXUZHzgDiG8i2gbZUeuBZ40W6U76ud0H/tq/Lb1WOzpqaCjp46amhiggiajI4omo1jGpsRETUiFwEUm7AASgAHzgLgD5wCqbNNhq18ptE2GWp6L4LUHgIXS1B4CF0zXAAAAAAAAAAAAAEP8B3Ypgx+CnYZz/Ad2KYMfgp2FsUSrABYAAAAAAAAAAAAAAAAAAAAAAAACU2kEptA1mD/AKPJ+9X7AMH/AEeT96v2AnLlWOH522FiuxFjds7PkTT87ein8wb9Vx7vTYh4S5FE/O1op/MG/Uce7U2IZZ8q5AAKKgAAAAAAAAAAAAAAAAAAAAAAABDPHx/K+wkhnj4/lfYBmgAzSAAAAAAAAAAAFAUC2vjm/OKjxD+wL45vzio8Q/sJjlDABAOhiEkAASQABJAAC4Pn+nmleKSYy3RXR6q6DOkDanEMQRqOfSxuVUZHGi6ucfZVuvgol7XVCmrqY6eM55cQ10tLLVzjDCLmX0LK618rreexSfFu4yiV3PriOPLWbemfCtRz1/PfNb+1vUdPoLpVilNjfcppBVrXySwuqMOxF7UbJUMZbPFKialkaiouZLZkXZdDk6f6hpa2WyPEu3qvpWv0+HcyqY+H0IAHc80AAEkAASQABJAAEkAASQAAAAAAACSAAJIABdhtE2GrXYbRNhnqejTBag8BC6WoPAQumS4AAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAASm0glNoGswf9Hk/er9gGD/AKPJ+9X7ATlyrHD887FKoXCFQ3buy5FE/O1op/Ht+q491psQ8K8iv62dFP49v1XHupNiGWfKmQACioAAAAAAAAAAAAAAAAAAAAAAAAQzx8fyvsJIZ4+P5X2AZoAM0gAAAAAAAAAABQFAtr45vzio8Q/sC+Ob84qPEP7CY5RLXqoAOhiAACCQAIJAAg+TV7VoeU3SWnqNUldFSVtOq/8AxIkj5p1vkvaqL8pPOfWjntMNCqHS+CndLPPQ4hRuV9HX01klp3KllTXqc1fK1dS/3Ofq9DvaU4Q6+i6n8PrRqTF05Y11M1a7lI0WpafXLRrU186p/wDDh5pY9fynvRE89l8xm9wmnqLzCaQaNrFs6UtDNztvPzefLf57HV6H6E0WiMVRK2onr8SrVa6rxCptzkyp4LURNTGJdbNTUnrXWeX0f07Uw1Yzz9HtfUfq+lq6M6elzLo0ChAp7j5oQKAAAAAgkACCQAAAAIAAUIAgBQgUAFAAAAAQvlNqmw1S7FNqmwz1PRpgtQeAhdLUHgIXTJcAAAAAAAAAAAAAQ/wHdimDH4KdhnP8B3Ypgx+CnYWxRKsAFgAAAAAAAAAAAAAAAAAAAAAAAAJTaQSm0DWYP+jyfvV+wDB/0eT96v2AnLlWOH57WIKlKTd0Oz5Ff1s6K/x7fquPdKbEPC/It+tnRX+Pb9Vx7oTYhlnyzyAAUVAAAAAAAAAAAAAAAAAAAAAAAACGePj+V9hJDPHx/K+wDNABmkAAAAAAAAAAAKAoFtfHN+cVHiH9gXxzfnFR4h/YTHKJa4AHSxAAAFwAAAAAAAAAAAAAAAAAAAAXAAAAAAAAAAAAAAAAAABdhtU2GqXYbVNhlqejTBag8BC6WoPAQumS4AAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAASm0glNoGswf9Hk/er9gGD/o8n71fsBOXKscPz2IJuUqbuh2nIr+tnRX+Pb9Vx7pTYh4W5Ff1s6Kfx7fquPdKbEMs+WeQACioAAAAAAAAAAAAAAAAAAAAAAAAQzx8fyvsJIZ4+P5X2AZoAM0gAAAAAAAAAABQFAtr45vzio8Q/sC+Ob84qPEP7CY5RLWkkA6WISQABJFyQIJIuABJAAIFAAIFAAIFBqKjS/R+lnkgnxejjlicrHsc9btcm1F1FNTUw0/OcxH6r6ennqeMImf0bgg0ndvo1/3ui9v8B3b6Nf8Ae6L21+4y/F6H/wBx+8Nfwmv/APE/tLeEGk7t9Gv+90Xt/gXaXS3Aa2ojpqbFqSWaV2VkbXrdy+ZCY6rRmajOP3hE9LrRFzhP7S25A1C5uwSQABJCAAFCAAFCAAFJIAAkgAFNsmw1Km2TYZavo0wWoPAQulqDwELpkuAAAAAAAAAAAAAIf4DuxTBj8FOwzn+A7sUwY/BTsLYolWACwAAAAAAAAAAAAAAAAAAAAAAAAAACmOKOJFRjGtRVuqInlBUAPziuQqkkHQ1dpyKr+dnRT+Pb9Vx7qTYh4V5FU/Ozop/Ht+q491JsQyz5UyAAUVAAAAAAAAAAAAAAAAAAAAAAAACGePj+V9hJDPHx/K+wDNABmkAAAAAAAAAAAKAoFtfHN+cVPiJPkqF8c35xU+Ik+SpMcolrQQDqYpBAAkEACQQAJBAAkEACQQAJPMWmekNRBpfjcTYolRldM1FW91s9T04eTtOv/OuPfzCf66nh/XMIy08b93ufQ85x1Mtvso7p6nqYf7/eO6ep6mH+/wB5pgfNdnD2fSd/P3bnunqeph/v950HJ/pBUVOm+BwuiiRr6tjVVL3TacMdLybf+f8AAP41n/Cmuho4Rq4+PWP7suo1s50sov0n+z1QmxCSE2ID7t8IkEAkSCABIIAEggASCABIIABdht02GoXYbdNhjq+i+C1B4CF0tQeAhdMmgAAAAAAAAAAAAAh/gO7FMGPwU7DOf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/OIWJsLHQ1dnyKp+dnRX+Pb9Vx7pTYh4Y5Fk/Oxor/Ht+q49zpsQy1OVMgAFFQAAAAAAAAAAAAAAAAAAAAAAAAhnj4/lfYSQzx8fyvsAzQAZpAAAAAAAAAAACgKBbXxzfnFT4iT5KhfHN+cVPiJPkqTHKJasC4udTAAuLgALi4AC4uAAuLgALi4AC4uAPPelfJXphiWlGL1tJg6yU9RWSyxP5+NMzVcqotldc9CXFzl6rpMOoiMc5nx7Orperz6eZywiPPu8zf6Pacf9kX6TF7xpI9Ecal0tk0RZRXxyKm6W+l5xuqLV32a+Xypqvc9aXPjdFh9Yn/ipxCvWkqEo10fbGlQsTubV2WPVmta/qucM/R9GPWf6f6d0fWNb2j+v+3Ff6Pacf8AZF+kxe8bvQjkv0uwjS/B8QrcJWKlpqpsksnPxrlal9dkdc+/XFy+H0jRxyjKJnx+n+lM/q+tljOMxHn9f9ibALi56rygC4uAAuLgALi4AC4uAAuLgALi4A3CbDTm4TYY6vo001qDwELpag8BC6ZNAAAAAAAAAAAAABD/AAHdimDH4KdhnP8AAd2KYMfgp2FsUSrABYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAH5y2JsV5SUadVNXY8i6fnX0V/j2/Vce5E2IeHuRhtuVXRb+Pb9Vx7hTYhjqcqZgAM1QAAAAAAAAAAAAAAAAAAAAAAAAhnj4/lfYSQzx8fyvsAzQAZpAAAAAAAAAAACgKBbXxzfnKpmq+J7U2qlilfHN+cuAadUVq2XUqeRSL+s3KtRdqIpGVu6nA17vwz7bT39Yv6zcZW7qcBlbupwJ7vwdtp7+sX9aG4yt3U4DK3dTgO78Hbae/rF/WbjK3dTgMrd1OA7vwdtp7+sX9ZuMrd1OAyt3U4Du/B22nv6xf1m4yt3U4DK3dTgO78Hbae/rF/WbjK3dTgMrd1OA7vwdtp7+sX9ZuMrd1OAyt3U4Du/B22nv6ycy2tmW3mvqNvlbupwGVu6nAju/B22nv6xf1m4yt3U4DK3dTgT3fg7bT39aC/rNxlbupwGVu6nAd34O209/WL+s3GVu6nAZW7qcB3fg7bT39Yv6zcZW7qcBlbupwHd+DttPf1i/rNxlbupwGVu6nAd34O209/WL+s3GVu6nAZW7qcB3fg7bT39Yv6zcZW7qcBlbupwHd+DttPf1i/rNxlbupwGVu6nAd34O21MbHSvRrUuqm3CIibERAZ5ZblscaWoPAQulqDwELpVYAAAAAAAAAAAAAQ/wAB3Ypgx+CnYZz/AAHdimDH4KdhbFEqwAWAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB+d2UnKV5SpGHXTenXcjTfzqaL/xzfquPbqbEPE/I423Klox/HN+q49sJsQx1eWefIADJQAAAAAAAAAAAAAAAAAAAAAAAAIZ4+P5X2ElLNU0fygM4AGaQAAAAAAAAAAAoAFtdUrPnQuFEjMyWLeaZupFavagF8GPzk/7Pgv3jnJ/2fBfvAyAY/OT/s+C/eOcn/Z8F+8DIBj85P8As+C/eOcn/Z8F+8DIBj85P+z4L945yf8AZ8F+8DIBj85P+z4L945yf9nwX7wMgGPzk/7Pgv3jnJ/2fBfvAyAY/OT/ALPgv3jnJ/2fBfvAyAY/OT/s+C/eOcn/AGfBfvAyAY/OT/s+C/eOcn/Z8F+8DIBj85P+z4L945yf9nwX7wMgGPzk/wCz4L945yf9nwX7wMgGPzk/7Pgv3jnJ/wBnwX7wMgGPzk/7Pgv3jnJ/2fBfvAyAY/OT/s+C/eOcn/Z8F+8DIBj85P8As+C/eOcn/Z8F+8DIBj85P+z4L945yf8AZ8F+8DIBj85P+z4L945yf9nwX7wMgKtkupj85P8As+C/eTaSTU9Ut5kTaBXD4CFwhqWJAAAAAAAAAAAAAAIf4DuxTBj8FOwzZFtG5fUphR+CnYWxRKsAFgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAfnujSpGFxGFSNO6nQ63kebblQ0Y/jm/Vce002IeMOSBv5z9Gf45v1XHs9NiHNrcstTkABkoAAAAAAAAAAAAAAAAAAAAAAAAFD23KyHKBKVkrEs5iPXzoth8IP6j/L8CtKRVS7nWXzIg6EnWLwK+Dyt/CD+o/yHwg/qP8AIudCTrF4DoSdYvAeDyt/CD+o/wAh8IP6j/IudCTrF4DoSdYvAeDyt/CD+o/yHwg/qP8AIudCTrF4DoSdYvAeDyt/CD+o/wAh8IP6j/IudCTrF4DoSdYvAeDyt/CD+o/yHwg/qP8AIudCTrF4DoSdYvAeDyt/CD+o/wAiOnu6j/Iu9CTrF4DoSdYvAeDytdOd1Ce3+A6c7qE9v8C70JOsXgOhJ1i8B4FrpzuoT2/wHTndQnt/gXehJ1i8B0JOsXgPAtdOd1Ce3+A6c7qE9v8AAu9CTrF4DoSdYvAeBa6c7qE9v8B053UJ7f4F3oSdYvAdCTrF4DwLXTndQnt/gOnO6hPb/Au9CTrF4DoSdYvAeBa6c7qE9v8AAdOd1Ce3+Bd6EnWLwHQk6xeA8C1053UJ7f4DpzuoT2/wLvQk6xeA6EnWLwHgWunO6hPb/AdOd1Ce3+Bd6EnWLwHQk6xeA8C1053UJ7f4DpzuoT2/wLvQk6xeA6EnWLwHgWunO6hPb/AdOd1Ce3+Bd6EnWLwHQk6xeA8C1053UJ7f4DpzuoT2/wAC70JOsXgOhJ1i8B4FrpzuoT2/wHTndQnt/gXehJ1i8B0JOsXgPAtdOd1Ce3+A6c7qE9v8C70JOsXgOhJ1i8B4FrpzuoT2/wAB053UJ7f4F3oSdYvAdCTrF4DwLXTndQnt/gOnO6hPb/Au9CTrF4DoSdYvAeBa6c7qE9v8B053UJ7f4F3oSdYvAdCTrF4DwLXTndQnt/gOnO6hPb/Au9CTrF4DoSdYvAeBa6c7qE9v8Cenu6j/ACLnQk6xeA6EnWLwHg8rfwg/qP8AIfCD+o/yLnQk6xeA6EnWLwHg8rfwg/qP8h8IP6j/ACLnQk6xeA6EnWLwHg8rfwg/qP8AIfCD+o/yLnQk6xeA6EnWLwHg8rfwg/qP8h8IP6j/ACLnQk6xeA6EnWLwHg8rfwg/qP8AIfCD+o/yLnQk6xeA6EnWLwHg8rfwg/qP8ienv6j/AC/Ar6EnWLwHQv2i8B4PK1JPJOmVURjfKiLdVJalip8CxJmvmTy6thCEwAAJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB4BRpUjStGlSIehTpdZyQttym6NfxrfquPZabEPG/JGn5zNG/41v1XHshNiHLr8stTkABizAAAAAAAAAAAAAAAAAAAAAAAACGeOjT1kkM8fH2/YBmgAzSAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFL35E1JdV1InnKiiTxkfav/ADLKv8Avan/AKfxGWXrG+z+JWarSasqKLC0fTTtp5ZKiCBJXNR3No+VrFWy6r2ctr6rgbLLL1jfZ/EZZesb7P4nGMxTE6OrpFfjE0qvqYoX088dL3yPe1rk/JuVyOTMq+bvF8m3JxXTebBMXWjrqCSCm6S5rat7HNhdAlK6VX84ve5s7HNy32JckdVll6xvs/iMsvWN9n8TmtHtPINI66mpabDquNJ4p5FkkdHaNYpObe1UR175lS1ktZTqAKEc5rka+2vY5Csol2s+V95WQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAiTxbuxTCjW7U7DNf4DuxTBj8FOwtiiVYALAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8EohVlVERbKiLsXzhNSpdL+ozZ6mCSkhjZTRtc3Pse9ct11bVPSp0ui5JE/OXo3/ABrfquPYqbEPHfJJ+svRv+Nb9Vx7ETYhydR/Ey1OQAGDMAAAAAAAAAAAAAAAAAAAAAAAAKWePj+V9hUUKqsc16JfKt7AZ4KGTRyJdr04lWdu8nEzSkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkEZ27ycRnbvJxAkolumV6Iq5V1onmKs7d5OIzt3k4gRzsa/728THxGkosWoKigrWRz0tTG6KWNy6ntVLKhkKsa7co/J/EAwKPBMFw98b6TDqCnfGlmOjhY1zdVtSolzKnipKpqNnjglal7I9EcmtFRdvqVU7FUu/k/iD8n8QDHpqSgo0alNT00CMRWt5tjW5UVbqiW86oimRzrN9vEfk/iD8n8QkUq5JHtRutGrdVTZ2FwjM1P9zeIzt3k4kCQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxGdu8nECQRnbvJxKZZ4oY3SSPa1rUuq32IBWClJGORFR7VRdd7k527ycQJBGdu8nEZ27ycQJBGdu8nEpdPGxWo57UV65W69q2v9gFT/Ad2KYMfgp2FyXEadY0SORJHPzNajdexbLwKGJZLFsUSqBSyRsiKrVuiOVvzotlKiwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPBhcWGRsbZHRvSN2x6tVGr2LsOl5MsGpMe02w6grcnNPVzka9Ltc5GqrUVPKl9dvLax95ZohpRXVdRhWLxUjsKhb+VkdC1YpmW2MTzr82XgY/UfqufS6uOnp6U5+szfHP+p9oev0nR46+GWeWpGNe/r+j4byS/rK0b/jW/Vcew02IeReTmnio+V3B6aB+eKHFHRsde+ZqZ0ReCHrpNiHbr5RlWUesPM1fE0AAwZgAAAAAAAAAAAAAAAAAAAAAAABDkJIRMz2t862AtOiR6+Dm+a5T0dOqX2TaIiNSyJZEBXcU1fR06tfZHR06tfZNoBuKavo6dWvsjo6dWvsm0A3FNX0dOrX2R0dOrX2TaAbimr6OnVr7I6OnVr7JtANxTV9HTq19kdHTq19k2gG4pq+jp1a+yOjp1a+ybQDcU1fR06tfZHR06tfZNoBuKavo6dWvsjo6dWvsm0A3FNX0dOrX2R0dOrX2TaAbimr6OnVr7I6OnVr7JtANxTV9HTq19kdHTq19k2gG4pq+jp1a+yOjp1a+ybQDcU1fR06tfZHR06tfZNoBuKavo6dWvsjo6dWvsm0A3FNX0dOrX2R0dOrX2TaAbimr6OnVr7I6OnVr7JtANxTV9HTq19kdHTq19k2gG4pq+jp1a+yOjp1a+ybQDcU1fR06tfZHR06tfZNoBuKavo6dWvsjo6dWvsm0A3FNX0dOrX2R0dOrX2TaAbimr6OnVr7I6OnVr7JtANxTV9HTq19kdHTq19k2gG4pq+jp1a+yOjp1a+ybQDcU1fR06tfZHR06tfZNoBuKavo6dWvsjo6dWvsm0A3FNX0dOrX2S1PROlRjWorERyOcuS6rbYnGxuS1UJLlRYlS6XVUVbX1KNxTRR4VIyWNzkSRkaZcqtXvkutlXVtRFKXYM9Y0jajWNyORyI1UzKq3T5vP2G2SWsY1Loq7Ld5fXZNS6/Kt9fksUsqKuJVV0LpLu16lS23Un9tfrG4pq1wmZJZXtazv81rtvdFVNWz1esj4MqIoVa2Nr1smrWmx6usmrzavIbqWepa2HLEqucl3pl1IUMnrcqPdFrVEvGjdiqttt9nluNxTVLhErsyusqqjmp3q2aiuRU7fLfhsLvwY9tFzLERJWuVzHKzUi5rp5DPbU1qOVHQ5tTdSNVNa2vr82teAbVVaqqZEVW2R1mL3upLrt17V1DcU17MMWN0jWuajbNRiKioqa0V1+3KhX8GuaiK3m1X/AHtW9pO/zWX5jKmmq3I68S2Rl2qjF1L5/wACwyoqkRrnQq5HWu1G2VO9vt7SYmxb+DZEYrfyOvMibbRKrlW7fXr9Wwr+D386rucRWXVMt1TvdqJ25lUqqVq2zOSLOrNSpbYt+9t83hBZatmxiuRFtraqr5de3s1AXqOF1PAkbst0VbZfN/a6+svGE2arRvgK5dapdipmTXw8iW9ZUyoqUc1ZYlay6otmqq9v2EjLBjTyVTHPWNiOampEy+pNd+Ja6TV98jY0c5qJdEYqImpFvf59gGcDBWeqa7O5jrZcupqqiuVEtZNvaS2oq5GXbHazb5lZtWyeTtuBmgxUlqsk6qxLtvkTKuv7/mIfPUNjhs38o9HXTIq3ts7LgZYMPpNSiq50TkYj9mRbq3y8CmOqqnKl4tSXzd4qKvq/47QM4FhiTPgRZHK2Rqu8HVm8xZV1TBbI2WS6M8K7teu/YBmgwUqqpzEcyJX3VLKjFRNq3T/jWS6orbLaBEtqvlXz7bdlv7gZoMN09Ux6NVEVVVbIjF12y+vZrXX6iuKSedcsjHwoiXzJqut/WBkgIuZEWypfyKgAAAAAAPCNLVz0VTFVU0r4Z4XI+ORi2Vrk2Kh2Nbyw6V12HuonVcEWduR80MeWRyeXXeyfMiHFR5lkajEu5VsiWvdVNg/DMXiR6voZ25M+a8Sd7ktnvq8l0v2nbr9Hoa2UZauETMcXDpx1csfGM033JL+svRv+Nb9Vx7ETYh475JFvyl6OfxrfquPYibEM+q/ihjnyAA5lAAAAAAAAAAAAAAAAAAAAAAAAAhnj4+37CSGePj+V9gGRWRzTUk0dNNzEzmOSOXLmyOtqW3lspz2fSjpVMisTmW1Mi1Ctyoj4nORrUb5e9RVf5F1eXYdMU8631r2JcpCWDgLK5mFxJiT3vqruzq/Lfwlt4OrZY2BRzrfX7Kk86343BQKgU86343BRzrfjcFIoVAp51vxuCjnW/G4KKFQKedb8bgo51vxuCihUCnnW/G4KOdb8bgooVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUc6343sqBUCnnW/G9lRzrfjeyoFQKedb8b2VHOt+N7KgVAp51vxvZUJIxzsqLr22XUoEv8B3Ypgx+CnYZz/Ad2KYMfgp2FsUSrABYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHgpNS6i7z8y3vLIt73u9dd9vEA9hq6vkk/WZo3/Gt+q49ipsQA4eq/ihTMAByqgAAAAAAAAAAAAAAAAAAAAAAABDPHx/K+wADLlW0bi3rujWpr/wCACscCrmnb6cCOZdvp7IBFpOZdvp7I5l2+nsgCw5l2+nsjmXb6eyALDmXb6eyOZdvp7IAsOZdvp7I5p28i/MALEIvkVLKmpUJALIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA1ky2x+H1RfeATCJbd/gO7FMGPwU7ACuKZVgAsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2Q==" alt="Ловля мячей">
            <div class="gdesc-sub">Суть игры</div>
            <ul class="gdesc-list">
            <li>Ракеткой внизу поля ловите падающие мячи — каждый пойманный даёт очки.</li>
            <li>За каждые 50 очков начисляется кубок, и в небо взлетает ракета.</li>
            <li>10 кубков — победа. 3 пропущенных мяча — конец игры.</li>
            <li>С каждым кубком мячи летят всё быстрее.</li>
            <li>Галочка «Музыка и звук» включает и выключает звук.</li>
            </ul>
            <div class="gdesc-sub">Управление</div>
            <table class="gdesc-table">
            <tr><th>Действие</th><th>Что делает</th></tr>
            <tr><td>Стрелки ← и →</td><td>Движение ракетки влево и вправо</td></tr>
            <tr><td>Кнопки ◀ и ▶ под полем</td><td>Движение на телефоне (появляются на сенсорных экранах)</td></tr>
            <tr><td>«Играть снова»</td><td>Начать заново после конца игры</td></tr>
            </table>
            </div>
            <div class="gdesc-section" id="gdesc-defend">
            <div class="gdesc-title">Спаси дома!</div>
            <img class="gdesc-img" src="data:image/jpeg;base64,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" alt="Спаси дома!">
            <div class="gdesc-sub">Суть игры</div>
            <ul class="gdesc-list">
            <li>Защитите 5 домов от падающих бомб, сбрасываемых с военных спутников: военный сбивает их выстрелами, строитель ремонтирует дома.</li>
            <li>5 раундов по 10, 20, 30, 40 и 50 спутников нужно сбить; между раундами меняется время года.</li>
            <li>Три бомбы разрушают дом вместе с жителями; потеря всех домов — поражение.</li>
            <li>За ремонт дома казна получает 10 ₽.</li>
            <li>Найм и ремонт: Строитель — 5 ₽, Военный — 10 ₽, Ремонт дома — 20 ₽.</li>
            <li>Все спутники сбиты — победный салют!</li>
            </ul>
            <div class="gdesc-sub">Управление</div>
            <table class="gdesc-table">
            <tr><th>Действие</th><th>Что делает</th></tr>
            <tr><td>Клик (тап) по военному или строителю</td><td>Выбрать персонажа — жёлтый маркер над головой</td></tr>
            <tr><td>Стрелки ← и →</td><td>Движение активного персонажа</td></tr>
            <tr><td>Пробел</td><td>Выстрел (военный) или ремонт дома (строитель, подойдите к дому)</td></tr>
            <tr><td>Кнопки под полем</td><td>На телефоне: движение, «● Действие», «↻ Персонаж»</td></tr>
            </table>
            </div>
            <div class="gdesc-section" id="gdesc-heritage">
            <div class="gdesc-title">Наследие</div>
            <img class="gdesc-img" src="data:image/jpeg;base64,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SMa0Sxjx9NSXAggkkk39qxIqzacsbvMPpcwzBwzWBNrgjU2F9Pb7FIr8cdE2piginY1xYY2Ntns4AuBJ0v4xGh4JxGxnw2Soo6mmlq5JhNG5g3jG2bccfFAVmbB5pa6mqPDHZICHZC2+vIHqFrrOon1ElNG+qjEcxF3MH5uvBXlLVofcbE2yNYcRmlaWnM5zi0C3kgWIPE3v1gWJVuDZ3FojEH47USFgF5ODneNe5GoOmnLQe2/RIlpTVR4XWsqIJHYi+RkdOYnMdcBz9fymh46j/uyxYsBxNgia7GJS6PJeUZi59jrcEluvHh7OGi36JaufbhWLxzQxurnSxA2dIHuDspNzcX5XAtw0WbUYQ+R9c+GpdA6pA1j0sQ0tuTx5cLcFs0SxqWYPUjwhjqx5jke0tAe+4aH3te+ni+Lp1alYcuC4wJGbquYWNdmJc+S7idCSL8tbcL8LLokSxphhNY/DKejqJIZ3RSAufJcl7RqLHiD1X5DqurrMInbiZqzWvc3IWNBaMwuOfXrYgWstoiWUwZKGqMMrG4jMXPYWtLmMGUnr8UA/Wr0cToaJsbrZmtANiT9Z1PyrIVE3mnIB827sKw4/JHYsw+bd2FYcfkjsVxSVaIi0CIiAiIgIiICIiAiIgIiICIiAiIgIiICIiAiIg8FDQ6K7v5je8shve93nW/HvRF9h1dX0Sf1mbN/31v7rl7FHAIi8PavWhjMREXlZEREBERAREQEREBERAREQEREBERAREQFDPPx/pfYiIM1ERc1EREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERAREQEREBERBDuC5jZaiqMDxfHqSoicIKusdiFPUfmPDwA5hPU5pbw6wQURSYuYly1MInLHLxiXS76L1jO9N9F6xneiLVOpvovWM7030XrGd6IlBv4vWM7038XrGd6IlBv4vWM7038XrGd6IlBv4vWM7038XrGd6IlBv4vWM7038XrGd6IlBv4vWM7038XrGd6IlBv4vWM7038XrGd6IlBv4vWM71TJI17cjCHE8upESkVO827sKw4/JHYiK4kq0RFoEREBERAREQEREBERAREQEREBERAREQEREBERB//2Q==" alt="Наследие">
            <div class="gdesc-sub">Суть игры</div>
            <ul class="gdesc-list">
            <li>Вам досталось 3 000 000 ₽, в семье 5 жителей, впереди 10 лет — 100 минут игры (10 минут = год). С 51-й минуты население вырастает до 10.</li>
            <li>Обязательные платежи: еда (каждые 20 сек), ЖКХ (каждые 80 сек; неуплата — штраф), одежда (каждые 2,5 мин), лекарства (каждые 5 мин), отдых (каждые 10 мин). Цены растут с инфляцией (старт 6%) и удваиваются после роста населения.</li>
            <li>Нет денег на еду или дом не куплены вовремя — погибает житель.</li>
            <li>Дома: нужно купить 2 — первый к концу 1-го года, второй начиная с 51-й минуты, уложиться в эти сроки, но не обязательно в это время.</li>
            <li>Вклад — ставка равна инфляции года, снять можно только в конце года; накопительный счёт — та же ставка, снять можно всегда.</li>
            <li>Биржа: акции трёх секторов (электроэнергетика 100 ₽, строительство 200 ₽, ритейл 300 ₽); тейк-профит — авто-продажа по заданной цене; налог 13% на прибыль акций и на проценты вкладов.</li>
            <li>Через 100 минут — подсчёт: победа, если итог больше 3 000 000 ₽. Гибель всех жителей — проигрыш. Подсчет общего количества потраченных денег за 10 лет и за 80 лет жизни людей.</li>
            </ul>
            <div class="gdesc-sub">Управление</div>
            <table class="gdesc-table">
            <tr><th>Действие</th><th>Что делает</th></tr>
            <tr><td>Кнопки правой колонки</td><td>Платежи, покупка домов, вклад, счёт, акции</td></tr>
            <tr><td>Поля с суммами</td><td>Вводятся цифрами, кнопка рядом выполняет операцию</td></tr>
            <tr><td>«Пауза»</td><td>Останавливает время игры</td></tr>
            <tr><td>«Сохранить и выйти»</td><td>Сохраняет прогресс в браузере</td></tr>
            </table>
            </div>
            <div class="gdesc-section" id="gdesc-nards">
            <div class="gdesc-title">Короткие нарды</div>
            <img class="gdesc-img" src="data:image/jpeg;base64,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Yht494P5SvcFxjGMRy5SV0NO3EKplZqasQasNljFw90J0g1zb2sb7geULdI6eOEOEcbWBzi46LQLuJuSfCe6p9FMjXsq1dRjOWsMxGrY1lTU07ZZWtbogOO8W5FleLjuK80U0UyLPi47icXHcV5opoqBZ8XHcTi47ivNFNFBZ8XHcTi47ivNFNFBZ8XHcTi47ivNFNFBZ8XHcTi47ivNFNFBZ8XHcTi47ivNBNBBaCAdxTthA5FcaCjoolTay3IqgFlEBRsgBERBB/aO6CrGPtR0K9kIEbie4VZRizQrUolOiIrAiIgIiICIiAiIgIiICIiAiIgIiICIiAojeoKI3oMZg/weT9afUiYP8Hk/Wn1Ipq5Vjh4A0VHRU+ipgxdWHTht3A03/NTK/wC3N+q5e3RuC8T8DjbcKWWP25v1XL2wNwWN3lnXyIiLJQREQEREBERAREQEREBERAREQEREBERAUj23CnUD3N53IAq5mCxDX+E7Cocem+KZ1lVhSXHZON/AnE2c93oVdjdR4/N8UzrTj83xTOtVuJM57vQnEmc93oTY3UePTfFM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePS/FM84px6X4pnnFVuJM57vQnEmc93oTY3UePTfFM604/N8UzrVbiTOe70JxJnPd6E2N1Hj83xTOtR49N8UzziqvEmc93oTibee70JsbqL5pJxZ1mt7g5VFoU8lOY26QNwN/dUoUwCIikEREBERAREQEREBERAREQEREBERAREQFEb1BRG9BjMH+DyfrT6kTB/g8n60+pFNXKscPBIapgxVAxTBq7cOptvA823Chlj9ub9Vy9pjcF4w4IG/5n5Z/bm/VcvZ43Bc17llc5ERFkoIiICIiAiIgIiICIiAiIgIiICIiAiIgKDPv0fSoqVn3+Pp9SC+REWaRERAREQEREBERAREQEREBERAREQEREBERAREQEREBSyOLQLC7ibAKZSSffI+k/QgaEh3ydTQmrf8aeoKdYjNNbLQ4TrYqo0mlPBE+cBt4mPla1zuyBaNhO0ggIMpq3/GnqCat/xp6gtEp8enZW0bIsxy1Mr6mKJ1M+qpJtMOc0PboxsDtgLjcHZoX3K+xrOdfgGK6iuw8xUBqXaNa5v+EadtK6U9kHXD9NjhbRtojyqRturf8AGnqCat/xp6gtVyznx+Za6lp48LMMU8NRI6V1Q12gYpdW4AAbbkgg7NhW2pIkDnNcGvIIO53hU6kl3s8b+qnUAiIgIiICIiAiIgIiICIiAiIgIiICIiAiIgIiICIiAiIghJ2jugqyjN2joV6/tHdBVjH2o6FalEp0RFYEREBERAREQEREBERAREQEREBERAREQFEb1BRG9BjMH+DyfrT6kTB/g8n60+pFNXKscPCYapg1ThqmAXfh1ts4IW24TctftrfquXssbgvG/BGP8zMt/trfquXsgbguW/yyuciIixZiIiAiIgIiICIiAiIgIiICIiAiIgIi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" alt="Короткие нарды">
            <div class="gdesc-sub">Суть игры</div>
            <ul class="gdesc-list">
            <li>Классические короткие нарды: два кубика на ход, дубль даёт 4 хода.</li>
            <li>Сбитая с бара шашка возвращается в дом соперника.</li>
            <li>Соберите все 15 шашек в доме и снимите их — кто первый снял все, тот победил.</li>
            <li>Ход нельзя пропустить, если есть возможность.</li>
            <li>Режимы: против компьютера, за одним устройством, через интернет по коду партии — с перепиской, как в шахматах.</li>
            </ul>
            <div class="gdesc-sub">Управление</div>
            <table class="gdesc-table">
            <tr><th>Действие</th><th>Что делает</th></tr>
            <tr><td>Клик по шашке или лунке</td><td>Показать возможные ходы</td></tr>
            <tr><td>Клик по цели</td><td>Сделать ход</td></tr>
            <tr><td>«Пропустить ход»</td><td>Активна, если ходить некуда</td></tr>
            <tr><td>«Новая игра»</td><td>Начать партию заново</td></tr>
            </table>
            </div>
    </div>
</div>
<script type="text/javascript">
    (function () {
        var overlay = document.getElementById("gdescOverlay");
        if (!overlay) return;
        var win = overlay.querySelector(".gdesc-window");
        var close = document.getElementById("gdescClose");
        function openDesc(key) {
            var secs = overlay.querySelectorAll(".gdesc-section");
            for (var i = 0; i < secs.length; i++) secs[i].style.display = "none";
            var sec = document.getElementById("gdesc-" + key);
            if (sec) { sec.style.display = "block"; }
            overlay.style.display = "block";
            if (win) win.scrollTop = 0;
        }
        function closeDesc() { overlay.style.display = "none"; }
        var btns = document.querySelectorAll(".btn-gdesc");
        for (var i = 0; i < btns.length; i++) {
            (function (b) {
                b.addEventListener("click", function () {
                    openDesc(b.getAttribute("data-desc"));
                });
            })(btns[i]);
        }
        if (close) close.addEventListener("click", closeDesc);
        overlay.addEventListener("click", function (e) { if (e.target === overlay) closeDesc(); });
        document.addEventListener("keydown", function (e) {
            if (e.key === "Escape" && overlay.style.display === "block") closeDesc();
        });
    })();
</script>
</body>
</html>
