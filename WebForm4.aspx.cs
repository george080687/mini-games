using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web;
using System.Web.Services;
using System.Web.UI;

namespace RW_txt
{
    public partial class WebForm4 : System.Web.UI.Page
    {
        // ---------- чат ----------
        private static readonly object ChatLock = new object();
        private const int ChatMaxLines = 200;

        // ---------- сетевые шахматы ----------
        private static readonly object NetLock = new object();
        private static readonly Dictionary<string, NetGame> NetGames = new Dictionary<string, NetGame>();
        private static readonly Random NetRnd = new Random();

        // ---------- короткие нарды (сеть) ----------
        private static readonly object BgLock = new object();
        private static readonly Dictionary<string, NardGame> BgGames = new Dictionary<string, NardGame>();

        // ---------- го (сеть) ----------
        private static readonly object GoLock = new object();
        private static readonly Dictionary<string, GoGame> GoGames = new Dictionary<string, GoGame>();
        // ---------- личные сообщения (сеть) ----------
        private static readonly object PmLock = new object();
        private static readonly Dictionary<string, PmDialog> PmDialogs = new Dictionary<string, PmDialog>();
        private static readonly Random PmRnd = new Random();

        protected void Page_Load(object sender, EventArgs e)
        {
            string op = Request["op"];
            if (string.IsNullOrEmpty(op)) return; // обычная загрузка страницы

            if (op == "icon")
            {
                Response.Clear();
                Response.ContentType = "image/png";
                Response.Cache.SetCacheability(HttpCacheability.Public);
                Response.BinaryWrite(IconBytes());
                Response.End();
                return;
            }

            // Session и Request доступны только здесь (в методе экземпляра)
            string sessionId = (Session != null) ? Session.SessionID : null;
            string code = Request["code"];
            string fromStr = Request["from"];
            string toStr = Request["to"];
            string promoStr = Request["promo"];

            Response.Clear();
            Response.ContentType = "application/json";
            if (op == "manifest") Response.ContentType = "application/manifest+json";
            else if (op == "sw") Response.ContentType = "application/javascript";
            Response.ContentEncoding = Encoding.UTF8;
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();

            string json;
            try
            {
                json = NetHandle(op, sessionId, code, fromStr, toStr, promoStr);
            }
            catch (Exception ex)
            {
                if (ex is System.Threading.ThreadAbortException) return;
                json = "{\"ok\":false,\"err\":\"" + JsonEsc(ex.Message) + "\"}";
            }
            if (json != null) Response.Write(json);
            Response.End();
        }

        // ============================================================
        // ЧАТ (формат строки: id|rev|time|name|sid|reply|flags|text)
        // ============================================================

        private static readonly object NameLock = new object();
        private static readonly Dictionary<string, string> ChatNames = new Dictionary<string, string>();
        private static readonly Dictionary<string, DateTime> ChatNameSeen = new Dictionary<string, DateTime>();

        private static string ChatFile
        {
            get { return HttpContext.Current.Server.MapPath("~/App_Data/chat.txt"); }
        }

        private static void ChatNameCleanup()
        {
            DateTime limit = DateTime.Now.AddHours(-24);
            List<string> dead = new List<string>();
            foreach (KeyValuePair<string, DateTime> kv in ChatNameSeen)
                if (kv.Value < limit) dead.Add(kv.Key);
            for (int i = 0; i < dead.Count; i++)
            {
                ChatNames.Remove(dead[i]);
                ChatNameSeen.Remove(dead[i]);
            }
        }

        // ============================================================
        // МЕДИА: ФОТО В ЧАТЕ (жизнь 30 секунд)
        // ============================================================

        private static readonly object MediaLock = new object();
        private class MediaFile
        {
            public string Token;
            public string OwnerSid;
            public string FilePath;
            public DateTime Created;
        }
        private static readonly Dictionary<string, MediaFile> MediaFiles = new Dictionary<string, MediaFile>();
        private static readonly Random MediaRnd = new Random();
        private const int MediaTtlSec = 30;
        private const int MediaMaxBytes = 700 * 1024;
        private const int MediaMaxCount = 300;

        private static string MediaDirPath()
        {
            return HttpContext.Current.Server.MapPath("~/App_Data/media");
        }

        private static void MediaCleanup()
        {
            List<string> dead = new List<string>();
            DateTime limit = DateTime.Now.AddSeconds(-60); // запас после 30 секунд жизни
            foreach (KeyValuePair<string, MediaFile> kv in MediaFiles)
                if (kv.Value.Created < limit) dead.Add(kv.Key);
            for (int i = 0; i < dead.Count; i++)
            {
                MediaFile mf = MediaFiles[dead[i]];
                MediaFiles.Remove(dead[i]);
                try { if (File.Exists(mf.FilePath)) File.Delete(mf.FilePath); }
                catch { }
            }
        }

        private static MediaFile MediaFind(string token, string ownerSid)
        {
            MediaCleanup();
            MediaFile mf;
            if (string.IsNullOrEmpty(token)) return null;
            if (!MediaFiles.TryGetValue(token, out mf)) return null;
            if (mf.OwnerSid != ownerSid) return null; // чужой токен подставить нельзя
            if (mf.Created.AddSeconds(MediaTtlSec) < DateTime.Now) return null;
            return mf;
        }

        private static void MediaRemoveByToken(string token, string ownerSid)
        {
            lock (MediaLock)
            {
                MediaCleanup();
                MediaFile mf;
                if (string.IsNullOrEmpty(token) || !MediaFiles.TryGetValue(token, out mf)) return;
                if (mf.OwnerSid != ownerSid) return;
                MediaFiles.Remove(token);
                try { if (File.Exists(mf.FilePath)) File.Delete(mf.FilePath); }
                catch { }
            }
        }

        // op=mediaup — приём фото (POST, в теле dataURL)
        private string MediaUp(string sessionId)
        {
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"нет сессии\"}";
            string body;
            using (StreamReader sr = new StreamReader(Request.InputStream, Encoding.UTF8))
                body = sr.ReadToEnd();
            body = (body ?? "").Trim();
            int b64 = body.IndexOf("base64,");
            if (b64 < 0) return "{\"ok\":false,\"err\":\"неверный формат фото\"}";
            byte[] bytes;
            try { bytes = Convert.FromBase64String(body.Substring(b64 + 7).Trim()); }
            catch { return "{\"ok\":false,\"err\":\"повреждённое фото\"}"; }
            if (bytes.Length == 0) return "{\"ok\":false,\"err\":\"пустое фото\"}";
            if (bytes.Length > MediaMaxBytes) return "{\"ok\":false,\"err\":\"фото больше 700 КБ\"}";
            bool isJpeg = bytes.Length > 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
            bool isPng = bytes.Length > 8 && bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47;
            if (!isJpeg && !isPng) return "{\"ok\":false,\"err\":\"только JPEG или PNG\"}";

            lock (MediaLock)
            {
                MediaCleanup();
                if (MediaFiles.Count >= MediaMaxCount)
                    return "{\"ok\":false,\"err\":\"слишком много фото, попробуйте позже\"}";
                string token;
                do
                {
                    StringBuilder sb = new StringBuilder();
                    for (int i = 0; i < 16; i++)
                        sb.Append("ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789"[MediaRnd.Next(56)]);
                    token = sb.ToString();
                } while (MediaFiles.ContainsKey(token));
                string dir = MediaDirPath();
                if (!Directory.Exists(dir)) Directory.CreateDirectory(dir);
                string path = Path.Combine(dir, token + (isPng ? ".png" : ".jpg"));
                File.WriteAllBytes(path, bytes);
                MediaFile mf = new MediaFile();
                mf.Token = token;
                mf.OwnerSid = sessionId;
                mf.FilePath = path;
                mf.Created = DateTime.Now;
                MediaFiles[token] = mf;
                return "{\"ok\":true,\"tok\":\"" + token + "\"}";
            }
        }

        // op=mediaget&tok=... — выдача фото по токену
        private string MediaGet(string sessionId, string token)
        {
            token = (token ?? "").Trim();
            MediaFile mf = null;
            lock (MediaLock)
            {
                MediaCleanup();
                MediaFile f;
                if (token.Length > 0 && MediaFiles.TryGetValue(token, out f)
                    && f.Created.AddSeconds(MediaTtlSec) >= DateTime.Now) mf = f;
            }
            if (mf == null)
            {
                HttpContext.Current.Response.StatusCode = 404;
                HttpContext.Current.Response.ContentType = "text/plain";
                HttpContext.Current.Response.Write("expired");
                HttpContext.Current.Response.End();
                return null;
            }
            try
            {
                byte[] bytes = File.ReadAllBytes(mf.FilePath);
                HttpContext.Current.Response.ContentType = mf.FilePath.EndsWith(".png") ? "image/png" : "image/jpeg";
                HttpContext.Current.Response.Cache.SetCacheability(HttpCacheability.NoCache);
                HttpContext.Current.Response.BinaryWrite(bytes);
            }
            catch
            {
                HttpContext.Current.Response.StatusCode = 404;
                HttpContext.Current.Response.ContentType = "text/plain";
                HttpContext.Current.Response.Write("expired");
            }
            HttpContext.Current.Response.End();
            return null;
        }

        // карта сроков для живых фото в отбираемых сообщениях: "токен:секунды;..."
        private static string MediaMapForLines(List<string> msgs)
        {
            Dictionary<string, int> rem = new Dictionary<string, int>();
            lock (MediaLock)
            {
                MediaCleanup();
                for (int i = 0; i < msgs.Count; i++)
                {
                    string[] p = msgs[i].Split(new char[] { '|' }, 9);
                    if (p.Length < 9 || p[7].Length == 0) continue;
                    MediaFile mf;
                    if (!MediaFiles.TryGetValue(p[7], out mf)) continue;
                    int sec = (int)(mf.Created.AddSeconds(MediaTtlSec) - DateTime.Now).TotalSeconds;
                    if (sec < 1) sec = 1;
                    rem[p[7]] = sec;
                }
                StringBuilder sb = new StringBuilder();
                List<string> keys = new List<string>(rem.Keys);
                for (int i = 0; i < keys.Count; i++)
                {
                    if (i > 0) sb.Append(";");
                    sb.Append(keys[i]).Append(":").Append(rem[keys[i]].ToString());
                }
                return sb.ToString();
            }
        }

        // op=chatcheck&name=ИМЯ — статус имени: free / mine / busy
        private string ChatCheckName(string sessionId, string name)
        {
            name = (name ?? "").Trim();
            if (name.Length == 0) return "{\"ok\":true,\"st\":\"free\"}";
            string key = name.ToLowerInvariant();
            lock (NameLock)
            {
                ChatNameCleanup();
                string owner = null;
                if (ChatNames.TryGetValue(key, out owner))
                {
                    ChatNameSeen[key] = DateTime.Now;
                    return "{\"ok\":true,\"st\":\"" + (owner == sessionId ? "mine" : "busy") + "\"}";
                }
            }
            return "{\"ok\":true,\"st\":\"free\"}";
        }

        // op=chatsend&name=&text=&reply=&ph= — отправка сообщения (ph — токен фото)
        private string ChatSend(string sessionId, string name, string text)
        {
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"нет сессии\"}";
            name = (name ?? "").Trim();
            text = (text ?? "").Trim().Replace("\r", " ").Replace("\n", " ");
            string ph = (Request["ph"] ?? "").Trim();
            if (ph.Length > 0 && MediaFind(ph, sessionId) == null)
                return "{\"ok\":false,\"err\":\"фото не найдено или срок истёк\"}";
            if (name.Length == 0) return "{\"ok\":false,\"err\":\"введите имя\"}";
            if (text.Length == 0 && ph.Length == 0) return "{\"ok\":false,\"err\":\"пустое сообщение\"}";
            if (name.Length > 50) name = name.Substring(0, 50);
            if (text.Length > 500) text = text.Substring(0, 500);
            if (text.IndexOf('|') >= 0) text = text.Replace('|', '/');

            string key = name.ToLowerInvariant();
            lock (NameLock)
            {
                ChatNameCleanup();
                string owner = null;
                if (ChatNames.TryGetValue(key, out owner) && owner != sessionId)
                    return "{\"ok\":false,\"err\":\"Имя «" + JsonEsc(name) + "» уже занято другим участником\"}";
                ChatNames[key] = sessionId;
                ChatNameSeen[key] = DateTime.Now;
            }

            lock (ChatLock)
            {
                List<string> lines = new List<string>();
                if (File.Exists(ChatFile))
                    lines.AddRange(File.ReadAllLines(ChatFile, Encoding.UTF8));

                int maxId = 0, maxRev = 0;
                for (int i = lines.Count - 1; i >= 0; i--)
                {
                    string[] p = lines[i].Split(new char[] { '|' }, 8);
                    int id = 0, rev = 0;
                    if (p.Length > 0 && int.TryParse(p[0], out id) && id > maxId) maxId = id;
                    if (p.Length > 1 && int.TryParse(p[1], out rev) && rev > maxRev) maxRev = rev;
                }

                string reply = (Request["reply"] ?? "").Trim();
                if (reply == "0") reply = "";
                string time = DateTime.Now.ToString("dd.MM.yyyy HH:mm");
                string line = (maxId + 1).ToString() + "|" + (maxRev + 1).ToString() + "|" + time + "|" + name + "|" + sessionId + "|" + reply + "||" + ph + "|" + text;

                lines.Add(line);
                if (lines.Count > ChatMaxLines)
                    lines.RemoveRange(0, lines.Count - ChatMaxLines);

                string dir = Path.GetDirectoryName(ChatFile);
                if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
                    Directory.CreateDirectory(dir);
                File.WriteAllLines(ChatFile, lines, Encoding.UTF8);
                return "{\"ok\":true,\"id\":" + (maxId + 1).ToString() + "}";
            }
        }

        // op=chatpoll&after=N&rev=N — новые и изменённые сообщения
        private List<string> ChatPoll(int after, int lastRev)
        {
            List<string> result = new List<string>();
            lock (ChatLock)
            {
                if (File.Exists(ChatFile))
                {
                    string[] lines = File.ReadAllLines(ChatFile, Encoding.UTF8);
                    for (int i = 0; i < lines.Length; i++)
                    {
                        string[] p = lines[i].Split(new char[] { '|' }, 9);
                        int id = 0, rev = 0;
                        if (p.Length == 4)
                        {
                            // старый формат: id|time|name|text
                            int.TryParse(p[0], out id);
                            p = new string[] { p[0], "0", p[1], p[2], "", "", "", "", p[3] };
                        }
                        else if (p.Length == 8)
                        {
                            // старый формат без фото: вставляем пустой токен
                            p = new string[] { p[0], p[1], p[2], p[3], p[4], p[5], p[6], "", p[7] };
                        }
                        if (p.Length < 9) continue;
                        if (!int.TryParse(p[0], out id)) continue;
                        int.TryParse(p[1], out rev);
                        if (id <= after && rev <= lastRev) continue;
                        result.Add(string.Join("|", p));
                    }
                }
            }
            return result;
        }

        // op=chatdel&id=N — пометить сообщение удалённым (только автор)
        private string ChatDel(string sessionId, int id)
        {
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"нет сессии\"}";
            lock (ChatLock)
            {
                if (!File.Exists(ChatFile)) return "{\"ok\":false,\"err\":\"нет файла\"}";
                string[] lines = File.ReadAllLines(ChatFile, Encoding.UTF8);
                bool found = false;
                for (int i = 0; i < lines.Length; i++)
                {
                    string[] p = lines[i].Split(new char[] { '|' }, 9);
                    int cur = 0;
                    if (p.Length > 0 && int.TryParse(p[0], out cur) && cur == id)
                    {
                        found = true;
                        if (p.Length < 8 || p[4] != sessionId)
                            return "{\"ok\":false,\"err\":\"можно удалять только свои сообщения\"}";
                        if (p[6].IndexOf("del") >= 0) return "{\"ok\":true}";
                        int rev = 0;
                        int.TryParse(p[1], out rev);
                        string tok = (p.Length > 7) ? p[7] : "";
                        string tail = (p.Length > 8) ? p[8] : "";
                        if (tok.Length > 0) MediaRemoveByToken(tok, sessionId);
                        lines[i] = p[0] + "|" + (rev + 1).ToString() + "|" + p[2] + "|" + p[3] + "|" + p[4] + "|" + p[5] + "|del||" + tail;
                    }
                }
                if (!found) return "{\"ok\":false,\"err\":\"сообщение не найдено\"}";
                File.WriteAllLines(ChatFile, lines, Encoding.UTF8);
                return "{\"ok\":true}";
            }
        }

        // op=chatedit&id=N&text=... — изменить сообщение/подпись (только автор)
        private string ChatEdit(string sessionId, int id, string text)
        {
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"нет сессии\"}";
            text = (text ?? "").Trim().Replace("\r", " ").Replace("\n", " ");
            if (text.Length == 0) return "{\"ok\":false,\"err\":\"пустое сообщение\"}";
            if (text.Length > 500) text = text.Substring(0, 500);
            if (text.IndexOf('|') >= 0) text = text.Replace('|', '/');
            lock (ChatLock)
            {
                if (!File.Exists(ChatFile)) return "{\"ok\":false,\"err\":\"нет файла\"}";
                string[] lines = File.ReadAllLines(ChatFile, Encoding.UTF8);
                bool found = false;
                for (int i = 0; i < lines.Length; i++)
                {
                    string[] p = lines[i].Split(new char[] { '|' }, 9);
                    if (p.Length == 8)
                        p = new string[] { p[0], p[1], p[2], p[3], p[4], p[5], p[6], "", p[7] };
                    else if (p.Length == 4)
                        p = new string[] { p[0], "0", p[1], p[2], "", "", "", "", p[3] };
                    int cur = 0;
                    if (p.Length > 0 && int.TryParse(p[0], out cur) && cur == id)
                    {
                        found = true;
                        if (p[4] != sessionId)
                            return "{\"ok\":false,\"err\":\"можно изменять только свои сообщения\"}";
                        if (p[6].IndexOf("del") >= 0) return "{\"ok\":false,\"err\":\"сообщение удалено\"}";
                        int rev = 0;
                        int.TryParse(p[1], out rev);
                        string fl = p[6];
                        if (fl.IndexOf("ed") < 0) fl = (fl + " ed").Trim();
                        lines[i] = p[0] + "|" + (rev + 1).ToString() + "|" + p[2] + "|" + p[3] + "|" + p[4] + "|" + p[5] + "|" + fl + "|" + p[7] + "|" + text;
                    }
                }
                if (!found) return "{\"ok\":false,\"err\":\"сообщение не найдено\"}";
                File.WriteAllLines(ChatFile, lines, Encoding.UTF8);
                return "{\"ok\":true}";
            }
        }

        // ============================================================
        // ЛИЧНЫЕ СООБЩЕНИЯ (по ключу, как сетевые партии)
        // ============================================================

        private class PmDialog
        {
            public string Code;
            public string ASession, BSession;
            public List<string> Chat = new List<string>();
            public int ChatNext = 1;
            public DateTime LastAccess = DateTime.Now;
        }

        private static void PmCleanup(DateTime older)
        {
            List<string> dead = new List<string>();
            foreach (KeyValuePair<string, PmDialog> kv in PmDialogs)
                if (kv.Value.LastAccess < older) dead.Add(kv.Key);
            for (int i = 0; i < dead.Count; i++) PmDialogs.Remove(dead[i]);
        }

        private static string PmRole(PmDialog d, string sessionId)
        {
            if (sessionId == d.ASession) return "a";
            if (sessionId == d.BSession) return "b";
            return null;
        }

        // op=pmcreate&name=ИМЯ — создать диалог, получить ключ
        private string PmCreate(string sessionId, string name)
        {
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"session unavailable\"}";
            name = (name ?? "").Trim();
            if (name.Length == 0) return "{\"ok\":false,\"err\":\"no name\"}";
            if (name.Length > 50) name = name.Substring(0, 50);

            lock (PmLock)
            {
                PmCleanup(DateTime.Now.AddMinutes(-15));

                string code;
                do
                {
                    StringBuilder sb = new StringBuilder();
                    string alpha = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
                    for (int i = 0; i < 6; i++) sb.Append(alpha[PmRnd.Next(alpha.Length)]);
                    code = sb.ToString();
                } while (PmDialogs.ContainsKey(code));

                PmDialog d = new PmDialog();
                d.Code = code;
                d.ASession = sessionId;
                d.LastAccess = DateTime.Now;
                PmDialogs[code] = d;

                return "{\"ok\":true,\"code\":\"" + code + "\",\"role\":\"a\"}";
            }
        }

        // op=pmjoin&code=КЛЮЧ&name=ИМЯ — войти в диалог по ключу
        private string PmJoin(string code, string sessionId, string name)
        {
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"session unavailable\"}";
            code = (code ?? "").Trim().ToUpperInvariant();
            name = (name ?? "").Trim();
            if (name.Length == 0) return "{\"ok\":false,\"err\":\"no name\"}";
            if (name.Length > 50) name = name.Substring(0, 50);

            lock (PmLock)
            {
                PmCleanup(DateTime.Now.AddMinutes(-15));
                PmDialog d = null;                                 // C# 4.0: объявляем до вызова
                if (!PmDialogs.TryGetValue(code, out d)) return "{\"ok\":false,\"err\":\"dialog not found\"}";
                d.LastAccess = DateTime.Now;

                if (sessionId == d.ASession) return "{\"ok\":true,\"code\":\"" + code + "\",\"role\":\"a\"}";
                if (d.BSession == null || sessionId == d.BSession)
                {
                    d.BSession = sessionId;
                    return "{\"ok\":true,\"code\":\"" + code + "\",\"role\":\"b\"}";
                }
                return "{\"ok\":false,\"err\":\"в диалоге уже общаются двое\"}";
            }
        }

        // op=pmsend&code=КЛЮЧ&name=ИМЯ&text=... — отправить личное сообщение
        private string PmSend(string code, string sessionId, string name)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            name = (name ?? "").Trim();
            string text = (Request["text"] ?? "").Trim().Replace("\r", " ").Replace("\n", " ");
            if (name.Length == 0) return "{\"ok\":false,\"err\":\"no name\"}";
            if (text.Length == 0) return "{\"ok\":false,\"err\":\"empty\"}";
            if (name.Length > 50) name = name.Substring(0, 50);
            if (text.Length > 500) text = text.Substring(0, 500);

            lock (PmLock)
            {
                PmDialog d = null;
                if (!PmDialogs.TryGetValue(code, out d)) return "{\"ok\":false,\"err\":\"dialog not found\"}";
                if (PmRole(d, sessionId) == null) return "{\"ok\":false,\"err\":\"not a member\"}";
                d.LastAccess = DateTime.Now;
                d.Chat.Add(d.ChatNext.ToString() + "|" + DateTime.Now.ToString("HH:mm:ss") + "|" + name + "|" + text);
                d.ChatNext++;
                if (d.Chat.Count > 1000) d.Chat.RemoveRange(0, d.Chat.Count - 1000);
                return "{\"ok\":true}";
            }
        }

        // op=pmpoll&code=КЛЮЧ&after=N — новые сообщения своего диалога
        private string PmPoll(string code, string sessionId, int after)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";

            lock (PmLock)
            {
                PmDialog d = null;
                if (!PmDialogs.TryGetValue(code, out d))
                    return "{\"ok\":false,\"err\":\"dialog closed\"}";
                if (PmRole(d, sessionId) == null) return "{\"ok\":false,\"err\":\"not a member\"}";
                d.LastAccess = DateTime.Now;

                StringBuilder sb = new StringBuilder("{\"ok\":true,\"m\":[");
                bool first = true;
                foreach (string line in d.Chat)
                {
                    int sep = line.IndexOf('|');
                    if (sep <= 0) continue;
                    int id = 0;                                    // C# 4.0: объявляем до вызова
                    if (!int.TryParse(line.Substring(0, sep), out id)) continue;
                    if (id <= after) continue;
                    if (!first) sb.Append(",");
                    first = false;
                    sb.Append("\"").Append(JsonEsc(line)).Append("\"");
                }
                sb.Append("]}");
                return sb.ToString();
            }
        }

        // op=pmclose&code=КЛЮЧ — покинуть режим: диалог и переписка удаляются целиком
        private string PmClose(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (PmLock)
            {
                PmDialog d = null;
                if (PmDialogs.TryGetValue(code, out d))
                {
                    if (sessionId != null && PmRole(d, sessionId) != null)
                        PmDialogs.Remove(code);
                }
                return "{\"ok\":true}";
            }
        }

        // ============================================================
        // PWA: манифест, иконка, сервис-воркер (base64 — без verbatim-строк)
        // ============================================================

        private const string ManifestB64 = "eyJuYW1lIjogItCf0LXRgNC10L/QuNGB0LrQsCDQuCDQvNC40L3QuC3QuNCz0YDRiyIsICJzaG9ydF9uYW1lIjogItCn0LDRgiIsICJzdGFydF91cmwiOiAiLi8iLCAic2NvcGUiOiAiLi8iLCAiZGlzcGxheSI6ICJzdGFuZGFsb25lIiwgImJhY2tncm91bmRfY29sb3IiOiAiI2Y0ZjZmOCIsICJ0aGVtZV9jb2xvciI6ICIjNDY1MDVjIiwgImljb25zIjogW3sic3JjIjogIi4vP29wPWljb24mc2l6ZT0xOTIiLCAic2l6ZXMiOiAiMTkyeDE5MiIsICJ0eXBlIjogImltYWdlL3BuZyJ9LCB7InNyYyI6ICIuLz9vcD1pY29uJnNpemU9NTEyIiwgInNpemVzIjogIjUxMng1MTIiLCAidHlwZSI6ICJpbWFnZS9wbmcifV19";

        private const string SwB64 = "CnZhciBsYXN0SWQgPSAwLCBwYWdlVXJsID0gbnVsbCwgYmFkZ2UgPSAwLCBteU5hbWUgPSBudWxsOwpzZWxmLmFkZEV2ZW50TGlzdGVuZXIoJ2luc3RhbGwnLCBmdW5jdGlvbiAoKSB7IHNlbGYuc2tpcFdhaXRpbmcoKTsgfSk7CnNlbGYuYWRkRXZlbnRMaXN0ZW5lcignYWN0aXZhdGUnLCBmdW5jdGlvbiAoZSkgeyBlLndhaXRVbnRpbChzZWxmLmNsaWVudHMuY2xhaW0oKSk7IH0pOwpzZWxmLmFkZEV2ZW50TGlzdGVuZXIoJ21lc3NhZ2UnLCBmdW5jdGlvbiAoZSkgewogICAgdmFyIGQgPSBlLmRhdGEgfHwge307CiAgICBpZiAodHlwZW9mIGQubGFzdElkID09PSAnbnVtYmVyJykgbGFzdElkID0gZC5sYXN0SWQ7CiAgICBpZiAoZC51cmwpIHBhZ2VVcmwgPSBkLnVybDsKICAgIGlmIChkLm5hbWUgIT0gbnVsbCkgbXlOYW1lID0gZC5uYW1lOwogICAgaWYgKGQuY2xlYXIpIHsgYmFkZ2UgPSAwOyBzZXRCYWRnZSgwKTsgfQp9KTsKZnVuY3Rpb24gc2V0QmFkZ2UobikgewogICAgdHJ5IHsKICAgICAgICBpZiAoc2VsZi5uYXZpZ2F0b3Iuc2V0QXBwQmFkZ2UpIHsKICAgICAgICAgICAgaWYgKG4gPiAwKSBzZWxmLm5hdmlnYXRvci5zZXRBcHBCYWRnZShNYXRoLm1pbihuLCA5OSkpOwogICAgICAgICAgICBlbHNlIHNlbGYubmF2aWdhdG9yLmNsZWFyQXBwQmFkZ2UoKTsKICAgICAgICB9CiAgICB9IGNhdGNoIChlcnIpIHt9Cn0KZnVuY3Rpb24gdGljaygpIHsKICAgIHZhciBiYXNlID0gcGFnZVVybCB8fCBzZWxmLnJlZ2lzdHJhdGlvbi5zY29wZTsKICAgIHZhciB1ID0gYmFzZSArIChiYXNlLmluZGV4T2YoJz8nKSA+PSAwID8gJyYnIDogJz8nKSArICdvcD1jaGF0cG9sbCZsYXN0SWQ9JyArIGxhc3RJZDsKICAgIHJldHVybiBmZXRjaCh1KS50aGVuKGZ1bmN0aW9uIChyKSB7IHJldHVybiByLm9rID8gci5qc29uKCkgOiBudWxsOyB9KS50aGVuKGZ1bmN0aW9uIChqKSB7CiAgICAgICAgaWYgKCFqKSByZXR1cm47CiAgICAgICAgdmFyIG1zZ3MgPSBPYmplY3QucHJvdG90eXBlLnRvU3RyaW5nLmNhbGwoaikgPT09ICdbb2JqZWN0IEFycmF5XScgPyBqIDogKGoubSB8fCBbXSk7CiAgICAgICAgZm9yICh2YXIgaSA9IDA7IGkgPCBtc2dzLmxlbmd0aDsgaSsrKSB7CiAgICAgICAgICAgIHZhciBwID0gU3RyaW5nKG1zZ3NbaV0pLnNwbGl0KCd8Jyk7CiAgICAgICAgICAgIHZhciBpZCA9IHBhcnNlSW50KHBbMF0sIDEwKSB8fCAwOwogICAgICAgICAgICBpZiAoaWQgPiBsYXN0SWQpIHsKICAgICAgICAgICAgICAgIGxhc3RJZCA9IGlkOwogICAgICAgICAgICAgICAgaWYgKG15TmFtZSA9PSBudWxsIHx8IHBbMl0gIT09IG15TmFtZSkgYmFkZ2UrKzsKICAgICAgICAgICAgfQogICAgICAgIH0KICAgICAgICBzZXRCYWRnZShiYWRnZSk7CiAgICB9KS5jYXRjaChmdW5jdGlvbiAoKSB7fSk7Cn0KdHJ5IHsKICAgIGlmIChzZWxmLnJlZ2lzdHJhdGlvbi5wZXJpb2RpY1N5bmMpIHsKICAgICAgICBzZWxmLnJlZ2lzdHJhdGlvbi5wZXJpb2RpY1N5bmMucmVnaXN0ZXIoJ2NoYXRwb2xsJywgeyBtaW5JbnRlcnZhbDogMTUgKiA2MCAqIDEwMDAgfSkuY2F0Y2goZnVuY3Rpb24gKCkge30pOwogICAgfQp9IGNhdGNoIChlKSB7fQpzZWxmLmFkZEV2ZW50TGlzdGVuZXIoJ3BlcmlvZGljc3luYycsIGZ1bmN0aW9uIChlKSB7CiAgICBpZiAoZS50YWcgPT09ICdjaGF0cG9sbCcpIGUud2FpdFVudGlsKHRpY2soKSk7Cn0pOwo=";

        private const string Icon192B64 = "iVBORw0KGgoAAAANSUhEUgAAAMAAAADACAYAAABS3GwHAAAFQ0lEQVR4nO3dS07cUBRF0UeUWSB6EeOjywjoZnyIHsoMEKJHWk9yiIGy3++ee/bqRuCSfXa5KvyuXl7f3gtg6sfqBwCsRACwRgCwRgCwRgCwRgCwRgCwRgCwRgCwRgCwRgCwRgCwRgCwRgCw9nP1A+jp9v559UOw8fhws/ohdHGl+vMAjD0W1SCkAmD0GpRikAiA4euKHkPoABh+HlFDCBkAw88rWgihAmD4PqKEEObrAIzfS5TrvfwOEOVEYJ2Vd4OldwDGj1LW7mBZAIwfW6v2sCQAxo89K3YxPQDGj6/M3sfUABg/LjFzJ9MCYPw4YtZepgTA+HHGjN0MD4Dxo8Xo/QwNgPGjh5E7CvOtEMAKwwLg2R89jdrTkAAYP0YYsSteAsFa9wB49sdIvffFHQDWugbAsz9m6Lkz7gCw1i0Anv0xU6+9cQeAtS4B8OyPFXrsjjsArBEArDX/WpSIL3/+/P61+iGkdH33tPoh7Gr5tSpp/j4Aox/v4zmOGsQR8gEw/HXquVcOQfo9AOOPQfk6SN4BlE94Vqp3g6Y7wIo3wIw/thXXp2WHUi+BGL8GpeskE4DSSYXO9ZIJABhBIgCVZxP8S+G6hQ9A4STic9GvX/gAgJFCBxD92QOXiXwdQwcAjEYAsBY2gMi3TRwX9XqGDQCYgQBgjQBgjQBgjQBgjQBgjQBgjQBgTfJngkf47GdZR3wBJ+uxFNkH8N0Pcdd/7zGYrMdSZv0S6MhvMGj9bQdZj6XONoAzF/7sWLIeKwPLAFou+NGPzXqsLCwDACq7AHo80136ObIeKxO7AIAtAoA1AoA1AoA1AoA1uwB6fOn/0s+R9ViZ2AUAbFkG0PJMd/Rjsx4rC8sASjl3wc+OJOuxMrANoJRjF751JFmPpc7+5wG+++NuPQeS9VjK7AOoZg4i67EUWb8EAggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1ggA1sIG4Pj3qjKLej3DBgDMQACwRgAYLurLn1KCBxD5xCGH0AEAo4UPgLuAtujXL3wApcQ/idincN0kAoAehfGXIhSAygmFFpkASiECFUrXSSqAUrROrpvruye56yMXQCmaJzo71eshGUCletKzUb4O8n8lsp58/hriXMqj35IPoNpeEGIYI8vot9IEsPXxQs0OIuNQspJ+DxAR49dCAB0xfj0E0Anj15TyPcBMDF8bd4AGjF8fAZzE+HMggBMYfx4EcBDjz4UADmD8+RDAhRh/TgRwAcafFwF8g/HnRgBfYPwaHh9uTn9sUwAtB46O8XvgDrCD8fsggA8YvxcC2GD8fpoDyPA+gN8yoat1f/Z3AIbvzToAxo8uASi+DGL8+nrszvIOwPhR2QXA+LHVLQCFl0GMP49ee7O5AzB+7Ll6eX177/kJb++fe3464D89X23Y3AGAPd0DUHgvAF2998UdANaGBMBdACOM2NWwOwARoKdRe+IlEMIb+WQ6NADuAohu+B2ACNBi9H6mvAQiApwxYzfT3gMQAY6YtZepb4KJAJeYuZPp/wtEBPjK7H0s+W9QIsCeFbtY9nUAIsDWqj10/3boo/j2aW+rnwiXB1ARgp/V4y8l0LdCRDgZmCfK9Q5zB9jibpBXlOFXIQOoCCGPaMOvQgdQEYKuqMOvJAKoCEFD9NFvSQWwRQyxKI1+SzaAPUQxh+rY96QKADgqzNcBgBUIANYIANYIANYIANYIANYIANYIANYIANYIANYIANYIANYIANb+As1CzSmZQDdOAAAAAElFTkSuQmCC";

        private const string Icon512B64 = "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";

        private string ManifestJson()
        {
            return Encoding.UTF8.GetString(Convert.FromBase64String(ManifestB64));
        }

        private string ServiceWorkerJs()
        {
            return Encoding.UTF8.GetString(Convert.FromBase64String(SwB64));
        }

        private byte[] IconBytes()
        {
            string size = Request["size"];
            string b64 = (size == "512") ? Icon512B64 : Icon192B64;
            try { return Convert.FromBase64String(b64); }
            catch { return new byte[0]; }
        }

        // ============================================================
        // ЛАЙКИ ЧАТА
        // ============================================================

        private static readonly object LikeLock = new object();
        private static readonly Dictionary<string, HashSet<int>> LikeMine = new Dictionary<string, HashSet<int>>();

        private static string LikesFile
        {
            get { return HttpContext.Current.Server.MapPath("~/App_Data/chat_likes.txt"); }
        }

        private static Dictionary<int, int> LoadLikes()
        {
            Dictionary<int, int> d = new Dictionary<int, int>();
            try
            {
                if (File.Exists(LikesFile))
                {
                    string[] lines = File.ReadAllLines(LikesFile, Encoding.UTF8);
                    for (int i = 0; i < lines.Length; i++)
                    {
                        string[] parts = lines[i].Split('|');
                        if (parts.Length < 2) continue;
                        int id = 0, cnt = 0;
                        if (int.TryParse(parts[0], out id) && int.TryParse(parts[1], out cnt) && cnt > 0)
                            d[id] = cnt;
                    }
                }
            }
            catch { }
            return d;
        }

        private static void SaveLikes(Dictionary<int, int> d)
        {
            try
            {
                List<string> lines = new List<string>();
                foreach (KeyValuePair<int, int> kv in d)
                    if (kv.Value > 0) lines.Add(kv.Key + "|" + kv.Value);
                string dir = Path.GetDirectoryName(LikesFile);
                if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
                    Directory.CreateDirectory(dir);
                File.WriteAllLines(LikesFile, lines, Encoding.UTF8);
            }
            catch { }
        }

        private string ChatLikeOp(string sessionId)
        {
            int id = 0;
            int.TryParse(Request["id"], out id);
            if (id <= 0) return "{\"ok\":false}";
            string sid = sessionId ?? "";

            lock (LikeLock)
            {
                if (LikeMine.Count > 10000) LikeMine.Clear();

                Dictionary<int, int> likes = LoadLikes();
                int cnt = 0;
                likes.TryGetValue(id, out cnt);

                HashSet<int> set = null;
                if (sid.Length > 0 && !LikeMine.TryGetValue(sid, out set))
                {
                    set = new HashSet<int>();
                    LikeMine[sid] = set;
                }
                bool mine = set != null && set.Contains(id);

                string act = Request["act"];
                if (act == "on")
                {
                    if (!mine) { cnt++; set.Add(id); mine = true; }
                }
                else if (act == "off")
                {
                    if (mine) { cnt = Math.Max(0, cnt - 1); set.Remove(id); mine = false; }
                }

                if (cnt > 0) likes[id] = cnt; else likes.Remove(id);
                SaveLikes(likes);

                return "{\"ok\":true,\"id\":" + id + ",\"likes\":" + cnt + ",\"mine\":" + (mine ? "1" : "0") + "}";
            }
        }

        // ============================================================
        // СЕТЕВЫЕ ШАХМАТЫ
        // ============================================================

        private sealed class NetGame
        {
            public char[] Board;
            public char Turn;
            public bool CastleK, CastleQ, Castlek, Castleq;
            public int Ep;
            public string Code;
            public string WSession, BSession;
            public int Count;
            public int LastFrom, LastTo;
            public int Over; // 0 - играем, 1 - мат: победили белые, 2 - мат: победили чёрные, 3 - пат
            public int WScore, DScore, BScore;
            public DateTime LastAccess;
            // переписка двух игроков этой партии: "id|w|b|текст"
            public List<string> Chat = new List<string>();
            public int ChatNext = 1;
            public int ChatSeenW = 0; // до какого id дочитали белые
            public int ChatSeenB = 0; // до какого id дочитали чёрные
        }

        private sealed class NetMove
        {
            public int From, To;
            public bool Promo, EpCapture, Dbl;
            public char Castle;
        }

        private static readonly int[,] KN_OFF = { { -2, -1 }, { -2, 1 }, { -1, -2 }, { -1, 2 }, { 1, -2 }, { 1, 2 }, { 2, -1 }, { 2, 1 } };
        private static readonly int[,] DIAG_OFF = { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } };
        private static readonly int[,] ORTH_OFF = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } };
        private static readonly int[,] ALL8_OFF = { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 }, { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } };

        // Все параметры приходят из Page_Load — статических обращений к Request нет
        private string NetHandle(string op, string sessionId, string code, string fromStr, string toStr, string promoStr)
        {
            if (op == "create") return NetCreate(sessionId);
            if (op == "join") return NetJoin(code, sessionId);
            if (op == "move") return NetMoveOp(code, sessionId, fromStr, toStr, promoStr);
            if (op == "poll") return NetPoll(code, sessionId);
            if (op == "resetscore") return NetResetScore(code, sessionId);
            if (op == "netchat") return NetChatSend(code, sessionId);
            if (op == "mediaup") return MediaUp(sessionId);
            if (op == "mediaget") return MediaGet(sessionId, Request["tok"]);

            if (op == "chatsend") return ChatSend(sessionId, Request["name"], Request["text"]);

            if (op == "chatdel")
            {
                int delId = 0;
                int.TryParse(Request["id"], out delId);
                return ChatDel(sessionId, delId);
            }

            if (op == "chatedit")
            {
                int editId = 0;
                int.TryParse(Request["id"], out editId);
                return ChatEdit(sessionId, editId, Request["text"]);
            }

            if (op == "chatcheck") return ChatCheckName(sessionId, Request["name"]);

            if (op == "chatpoll")
            {
                int after = 0, rev = 0;
                int.TryParse(Request["after"], out after);
                int.TryParse(Request["rev"], out rev);
                List<string> msgs = ChatPoll(after, rev);

                StringBuilder csb = new StringBuilder("{\"ok\":true,\"m\":[");
                for (int i = 0; i < msgs.Count; i++)
                {
                    if (i > 0) csb.Append(",");
                    csb.Append("\"").Append(JsonEsc(msgs[i])).Append("\"");
                }
                csb.Append("]");

                StringBuilder lb = new StringBuilder();
                StringBuilder mb = new StringBuilder();
                lock (LikeLock)
                {
                    Dictionary<int, int> likes = LoadLikes();
                    List<int> ids = new List<int>(likes.Keys);
                    ids.Sort();
                    for (int i = 0; i < ids.Count; i++)
                    {
                        if (lb.Length > 0) lb.Append(";");
                        lb.Append(ids[i]).Append(":").Append(likes[ids[i]]);
                    }
                    HashSet<int> set;
                    if (!string.IsNullOrEmpty(sessionId) && LikeMine.TryGetValue(sessionId, out set))
                    {
                        List<int> mids = new List<int>(set);
                        mids.Sort();
                        for (int i = 0; i < mids.Count; i++)
                            if (likes.ContainsKey(mids[i]))
                            {
                                if (mb.Length > 0) mb.Append(",");
                                mb.Append(mids[i]);
                            }
                    }
                }
                csb.Append(",\"ph\":\"").Append(MediaMapForLines(msgs)).Append("\",\"l\":\"").Append(lb.ToString()).Append("\",\"mine\":\"").Append(mb.ToString()).Append("\",\"sid\":");
                if (string.IsNullOrEmpty(sessionId)) csb.Append("null");
                else csb.Append("\"").Append(JsonEsc(sessionId)).Append("\"");
                csb.Append("}");
                return csb.ToString();
            }

            if (op == "manifest") return ManifestJson();
            if (op == "sw") return ServiceWorkerJs();
            if (op == "chatlike") return ChatLikeOp(sessionId);
            if (op == "pmcreate") return PmCreate(sessionId, Request["name"]);
            if (op == "pmjoin") return PmJoin(code, sessionId, Request["name"]);
            if (op == "pmsend") return PmSend(code, sessionId, Request["name"]);
            if (op == "pmpoll")
            {
                int pmafter = 0;                                   // C# 4.0: объявляем до вызова
                int.TryParse(Request["after"], out pmafter);
                return PmPoll(code, sessionId, pmafter);
            }
            if (op == "pmclose") return PmClose(code, sessionId);

            if (op == "bgcreate") return BgCreate(sessionId, Request["ptok"]);
            if (op == "bgjoin") return BgJoin(code, sessionId, Request["ptok"]);
            if (op == "bgmove") return BgMoveOp(code, sessionId, fromStr, toStr, Request["die"]);
            if (op == "bgpass") return BgPass(code, sessionId);
            if (op == "bgpoll") return BgPoll(code, sessionId);
            if (op == "bgchat") return BgChat(code, sessionId);
            if (op == "bgnew") return BgNew(code, sessionId);
            if (op == "gocreate") return GoCreate(sessionId, Request["ptok"]);
            if (op == "gojoin") return GoJoin(code, sessionId, Request["ptok"]);
            if (op == "gomove") return GoMoveOp(code, sessionId, fromStr);
            if (op == "gopass") return GoPassOp(code, sessionId);
            if (op == "gopoll") return GoPollOp(code, sessionId);
            if (op == "gochat") return GoChatOp(code, sessionId);
            if (op == "gonew") return GoNewOp(code, sessionId);

            return "{\"ok\":false,\"err\":\"unknown op\"}";
        }

        // op=netchat&code=КОД&text=... — отправить сообщение сопернику по партии
        private string NetChatSend(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (NetLock)
            {
                NetGame g = null;
                if (!NetGames.TryGetValue(code, out g))
                    return "{\"ok\":false,\"err\":\"game not found\"}";
                string role = NetRole(g, sessionId);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                g.LastAccess = DateTime.Now;
                string text = (Request["text"] ?? "").Trim().Replace("\r", " ").Replace("\n", " ");
                if (text.Length == 0) return "{\"ok\":false,\"err\":\"empty\"}";
                if (text.Length > 300) text = text.Substring(0, 300);
                g.Chat.Add(g.ChatNext.ToString() + "|" + role + "|" + text);
                g.ChatNext++;
                if (g.Chat.Count > 200) g.Chat.RemoveRange(0, g.Chat.Count - 200);
                return "{\"ok\":true}";
            }
        }

        private static string NetRole(NetGame g, string sessionId)
        {
            if (string.IsNullOrEmpty(sessionId)) return null;
            if (sessionId == g.WSession) return "w";
            if (sessionId == g.BSession) return "b";
            return null;
        }

        private static void NetCleanup(DateTime cutoff)
        {
            List<string> expired = new List<string>();
            foreach (KeyValuePair<string, NetGame> kv in NetGames)
                if (kv.Value.LastAccess < cutoff) expired.Add(kv.Key);
            for (int i = 0; i < expired.Count; i++) NetGames.Remove(expired[i]);
        }

        // ============================================================
        // КОРОТКИЕ НАРДЫ (сеть)
        // ============================================================

        private sealed class NardGame
        {
            public int[] P;             // 1..24: +белые, -чёрные; 0 = бар/вывод
            public int WBar, BBar, WOff, BOff;
            public string Turn;
            public List<int> Dice;
            public string Code, WSession, BSession, WToken, BToken;
            public int Count, Over, WScore, BScore;
            public int LastFrom, LastTo;
            public List<string> Chat = new List<string>();
            public int ChatNext = 1;
            public DateTime LastAccess;
        }

        private static int[] BgStartBoard()
        {
            return new int[] { 0, -2, 0, 0, 0, 0, 5, 0, 3, 0, 0, 0, -5, 5, 0, 0, 0, -3, 0, -5, 0, 0, 0, 0, 2 };
        }

        private static List<int> BgRoll()
        {
            List<int> d = new List<int>();
            int a = NetRnd.Next(1, 7), b = NetRnd.Next(1, 7);
            if (a == b) { d.Add(a); d.Add(a); d.Add(a); d.Add(a); }
            else { d.Add(a > b ? a : b); d.Add(a > b ? b : a); }
            return d;
        }

        private static bool BgOpen(NardGame g, string pl, int t)
        {
            int c = g.P[t];
            if (pl == "w") return c >= -1;
            return c <= 1;
        }

        private static bool BgAllHome(NardGame g, string pl)
        {
            int p;
            if (pl == "w")
            {
                if (g.WBar > 0) return false;
                for (p = 7; p <= 24; p++) if (g.P[p] > 0) return false;
                return true;
            }
            if (g.BBar > 0) return false;
            for (p = 1; p <= 18; p++) if (g.P[p] < 0) return false;
            return true;
        }

        private static int BgFarthest(NardGame g, string pl)
        {
            int best = 0, p;
            if (pl == "w") { for (p = 1; p <= 6; p++) if (g.P[p] > 0) best = p; }
            else { for (p = 24; p >= 19; p--) if (g.P[p] < 0) best = p; }
            return best;
        }

        private static List<int[]> BgLegalMoves(NardGame g)
        {
            List<int[]> res = new List<int[]>();
            string pl = g.Turn;
            bool fromBar = (pl == "w") ? g.WBar > 0 : g.BBar > 0;
            for (int di = 0; di < g.Dice.Count; di++)
            {
                int d = g.Dice[di];
                if (fromBar)
                {
                    int t = (pl == "w") ? 25 - d : d;
                    if (BgOpen(g, pl, t)) res.Add(new int[] { pl == "w" ? 25 : 0, t, d });
                    continue;
                }
                for (int p = 1; p <= 24; p++)
                {
                    int own = g.P[p];
                    if (pl == "w" && own <= 0) continue;
                    if (pl == "b" && own >= 0) continue;
                    int t2 = (pl == "w") ? p - d : p + d;
                    if (t2 >= 1 && t2 <= 24)
                    {
                        if (BgOpen(g, pl, t2)) res.Add(new int[] { p, t2, d });
                    }
                    else if (pl == "w" && t2 <= 0 && BgAllHome(g, pl))
                    {
                        if (p == d || (d > p && BgFarthest(g, pl) == p)) res.Add(new int[] { p, 0, d });
                    }
                    else if (pl == "b" && t2 >= 25 && BgAllHome(g, pl))
                    {
                        int bp = 25 - p;
                        if (bp == d || (d > bp && BgFarthest(g, pl) == p)) res.Add(new int[] { p, 25, d });
                    }
                }
            }
            return res;
        }

        private static void BgApply(NardGame g, int from, int to, int die)
        {
            string pl = g.Turn;
            if (from == 25) g.WBar--;
            else if (from == 0) g.BBar--;
            else g.P[from] += (pl == "w" ? -1 : 1);
            if (to == 0) g.WOff++;
            else if (to == 25) g.BOff++;
            else
            {
                int c = g.P[to];
                if (pl == "w" && c == -1) { g.BBar++; g.P[to] = 1; }
                else if (pl == "b" && c == 1) { g.WBar++; g.P[to] = -1; }
                else g.P[to] = c + (pl == "w" ? 1 : -1);
            }
            g.Dice.Remove(die);
            g.LastFrom = from; g.LastTo = to;
            if (g.WOff == 15) { g.Over = 1; g.WScore++; }
            else if (g.BOff == 15) { g.Over = 2; g.BScore++; }
        }

        private static void BgSwitch(NardGame g)
        {
            g.Turn = (g.Turn == "w") ? "b" : "w";
            g.Dice = BgRoll();
            g.LastFrom = -1; g.LastTo = -1;
            g.Count++;
        }

        private static string BgRole(NardGame g, string sessionId, string token)
        {
            if (!string.IsNullOrEmpty(token))
            {
                if (token == g.WToken) return "w";
                if (token == g.BToken) return "b";
                return null;
            }
            if (string.IsNullOrEmpty(sessionId)) return null;
            if (sessionId == g.WSession) return "w";
            if (sessionId == g.BSession) return "b";
            return null;
        }

        private string BgStateJson(NardGame g, string role)
        {
            StringBuilder sb = new StringBuilder();
            sb.Append("{\"ok\":true,\"code\":\"").Append(g.Code).Append("\"");
            sb.Append(",\"count\":").Append(g.Count);
            if (role != null) sb.Append(",\"role\":\"").Append(role).Append("\"");
            int players = (g.WSession != null ? 1 : 0) + (g.BSession != null ? 1 : 0);
            sb.Append(",\"players\":").Append(players);
            sb.Append(",\"board\":[");
            for (int i = 1; i <= 24; i++) { if (i > 1) sb.Append(","); sb.Append(g.P[i]); }
            sb.Append("]");
            sb.Append(",\"wbar\":").Append(g.WBar).Append(",\"bbar\":").Append(g.BBar);
            sb.Append(",\"woff\":").Append(g.WOff).Append(",\"boff\":").Append(g.BOff);
            sb.Append(",\"turn\":\"").Append(g.Turn).Append("\"");
            sb.Append(",\"dice\":[");
            for (int i = 0; i < g.Dice.Count; i++) { if (i > 0) sb.Append(","); sb.Append(g.Dice[i]); }
            sb.Append("]");
            sb.Append(",\"over\":").Append(g.Over);
            sb.Append(",\"wscore\":").Append(g.WScore).Append(",\"bscore\":").Append(g.BScore);
            sb.Append(",\"lastfrom\":").Append(g.LastFrom).Append(",\"lastto\":").Append(g.LastTo);
            sb.Append(",\"chat\":[");
            for (int i = 0; i < g.Chat.Count; i++) { if (i > 0) sb.Append(","); sb.Append("\"").Append(JsonEsc(g.Chat[i])).Append("\""); }
            sb.Append("]}");
            return sb.ToString();
        }

        private string BgCreate(string sessionId, string token)
        {
            if (string.IsNullOrEmpty(sessionId))
                return "{\"ok\":false,\"err\":\"session unavailable\"}";
            lock (BgLock)
            {
                List<string> expired = new List<string>();
                DateTime cutoff = DateTime.Now.AddHours(-6);
                foreach (KeyValuePair<string, NardGame> kv in BgGames)
                    if (kv.Value.LastAccess < cutoff) expired.Add(kv.Key);
                for (int i = 0; i < expired.Count; i++) BgGames.Remove(expired[i]);

                string code;
                do
                {
                    StringBuilder sb = new StringBuilder();
                    string alpha = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
                    for (int i = 0; i < 6; i++) sb.Append(alpha[NetRnd.Next(alpha.Length)]);
                    code = sb.ToString();
                } while (BgGames.ContainsKey(code));

                NardGame g = new NardGame();
                g.Code = code;
                g.P = BgStartBoard();
                g.Turn = "w";
                g.Dice = BgRoll();
                g.LastFrom = -1; g.LastTo = -1;
                g.WSession = sessionId;
                g.WToken = token;
                g.LastAccess = DateTime.Now;
                BgGames[code] = g;
                return BgStateJson(g, "w");
            }
        }

        private string BgJoin(string code, string sessionId, string token)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (BgLock)
            {
                NardGame g = null;
                if (!BgGames.TryGetValue(code, out g))
                    return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                if (!string.IsNullOrEmpty(token))
                {
                    if (token == g.WToken) return BgStateJson(g, "w");
                    if (token == g.BToken) return BgStateJson(g, "b");
                    if (g.BToken == null)
                    {
                        g.BSession = sessionId;
                        g.BToken = token;
                        return BgStateJson(g, "b");
                    }
                    return "{\"ok\":false,\"err\":\"game is full\"}";
                }
                if (!string.IsNullOrEmpty(sessionId) && sessionId == g.WSession) return BgStateJson(g, "w");
                if (!string.IsNullOrEmpty(sessionId) && sessionId == g.BSession) return BgStateJson(g, "b");
                if (g.BSession == null && g.BToken == null)
                {
                    g.BSession = sessionId;
                    g.BToken = token;
                    return BgStateJson(g, "b");
                }
                return "{\"ok\":false,\"err\":\"game is full\"}";
            }
        }

        private string BgMoveOp(string code, string sessionId, string fromStr, string toStr, string dieStr)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            int from = 0, to = 0, die = 0;
            int.TryParse(fromStr, out from);
            int.TryParse(toStr, out to);
            int.TryParse(dieStr, out die);
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (BgLock)
            {
                NardGame g = null;
                if (!BgGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                string role = BgRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                if (g.Over != 0) return "{\"ok\":false,\"err\":\"game is over\"}";
                if (g.Turn != role) return "{\"ok\":false,\"err\":\"not your turn\"}";
                List<int[]> mvs = BgLegalMoves(g);
                int[] chosen = null;
                for (int i = 0; i < mvs.Count; i++)
                {
                    if (mvs[i][0] != from || mvs[i][1] != to) continue;
                    if (die > 0 && mvs[i][2] != die) continue;
                    chosen = mvs[i];
                    break;
                }
                if (chosen == null) return "{\"ok\":false,\"err\":\"bad move\"}";
                BgApply(g, chosen[0], chosen[1], chosen[2]);
                g.Count++;
                if (g.Over == 0 && (g.Dice.Count == 0 || BgLegalMoves(g).Count == 0)) BgSwitch(g);
                return BgStateJson(g, role);
            }
        }

        private string BgPass(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (BgLock)
            {
                NardGame g = null;
                if (!BgGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                string role = BgRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                if (g.Over != 0) return "{\"ok\":false,\"err\":\"game is over\"}";
                if (g.Turn != role) return "{\"ok\":false,\"err\":\"not your turn\"}";
                if (BgLegalMoves(g).Count > 0) return "{\"ok\":false,\"err\":\"moves exist\"}";
                BgSwitch(g);
                return BgStateJson(g, role);
            }
        }

        private string BgPoll(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (BgLock)
            {
                NardGame g = null;
                if (!BgGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                string role = BgRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                return BgStateJson(g, role);
            }
        }

        private string BgChat(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (BgLock)
            {
                NardGame g = null;
                if (!BgGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                string role = BgRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                g.LastAccess = DateTime.Now;
                string text = (Request["text"] ?? "").Trim().Replace("\r", " ").Replace("\n", " ");
                if (text.Length == 0) return "{\"ok\":false,\"err\":\"empty\"}";
                if (text.Length > 300) text = text.Substring(0, 300);
                g.Chat.Add(g.ChatNext.ToString() + "|" + role + "|" + text);
                g.ChatNext++;
                if (g.Chat.Count > 200) g.Chat.RemoveRange(0, g.Chat.Count - 200);
                return "{\"ok\":true}";
            }
        }

        private string BgNew(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (BgLock)
            {
                NardGame g = null;
                if (!BgGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                string role = BgRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                g.P = BgStartBoard();
                g.WBar = g.BBar = g.WOff = g.BOff = 0;
                g.Turn = "w";
                g.Dice = BgRoll();
                g.Over = 0;
                g.LastFrom = -1; g.LastTo = -1;
                g.Count++;
                g.LastAccess = DateTime.Now;
                return BgStateJson(g, role);
            }
        }

        // ============================================================
        // ГО (сеть)
        // ============================================================

        private sealed class GoGame
        {
            public int[] B;             // 361 пункт: 0 пусто, 1 чёрные, 2 белые
            public string Turn;         // "b" - ход чёрных, "w" - ход белых
            public int Passes;          // пасов подряд
            public int Over;            // 0 играем, 1 победа чёрных, 2 победа белых
            public int WScore, BScore;  // счёт побед по партиям
            public int Ko;              // индекс запрещённого ко-пункта или -1
            public int LastTo;          // последний поставленный камень или -1
            public int CapB, CapW;      // сколько камней захвачено каждым
            public double FB, FW;       // очки при подсчёте (FW уже с коми)
            public string Code, WSession, BSession, WToken, BToken;
            public int Count;
            public List<string> Chat = new List<string>();
            public int ChatNext = 1;
            public DateTime LastAccess;
        }

        private static readonly int[] GoDr = new int[] { -1, 1, 0, 0 };
        private static readonly int[] GoDc = new int[] { 0, 0, -1, 1 };

        private static int[] GoStartBoard()
        {
            int[] b = new int[361];
            for (int i = 0; i < 361; i++) b[i] = 0;
            return b;
        }

        // Группа камней одного цвета и её дыхания
        private static void GoGroup(int[] b, int start, List<int> stones, HashSet<int> libs)
        {
            int color = b[start];
            bool[] seen = new bool[361];
            int[] stack = new int[361];
            int top = 0;
            stack[top++] = start;
            seen[start] = true;
            while (top > 0)
            {
                int p = stack[--top];
                stones.Add(p);
                int r = p / 19, c = p % 19;
                for (int k = 0; k < 4; k++)
                {
                    int rr = r + GoDr[k], cc = c + GoDc[k];
                    if (rr < 0 || rr > 18 || cc < 0 || cc > 18) continue;
                    int n = rr * 19 + cc;
                    if (b[n] == 0) libs.Add(n);
                    else if (b[n] == color && !seen[n]) { seen[n] = true; stack[top++] = n; }
                }
            }
        }

        // Попытка хода: возвращает новую позицию или null, если ход невозможен
        private static int[] GoTryPlay(GoGame g, int idx, out int captured, out int newKo)
        {
            captured = 0; newKo = -1;
            if (g.B[idx] != 0 || idx == g.Ko) return null;
            int me = (g.Turn == "b") ? 1 : 2;
            int op = (me == 1) ? 2 : 1;
            int[] b2 = (int[])g.B.Clone();
            b2[idx] = me;
            int r = idx / 19, c = idx % 19;
            List<int> caps = new List<int>();
            for (int k = 0; k < 4; k++)
            {
                int rr = r + GoDr[k], cc = c + GoDc[k];
                if (rr < 0 || rr > 18 || cc < 0 || cc > 18) continue;
                int n = rr * 19 + cc;
                if (b2[n] != op) continue;
                List<int> st = new List<int>();
                HashSet<int> ls = new HashSet<int>();
                GoGroup(b2, n, st, ls);
                if (ls.Count == 0)
                    for (int i = 0; i < st.Count; i++) { b2[st[i]] = 0; caps.Add(st[i]); }
            }
            if (caps.Count == 0)
            {
                List<int> st = new List<int>();
                HashSet<int> ls = new HashSet<int>();
                GoGroup(b2, idx, st, ls);
                if (ls.Count == 0) return null; // самоубийственный ход
            }
            if (caps.Count == 1)
            {
                List<int> st = new List<int>();
                HashSet<int> ls = new HashSet<int>();
                GoGroup(b2, idx, st, ls);
                if (st.Count == 1 && ls.Count == 1) newKo = caps[0];
            }
            captured = caps.Count;
            return b2;
        }

        // Подсчёт площади: камни + окружённые пустые пункты, белым коми 6,5
        private static void GoScore(GoGame g)
        {
            int sb = 0, sw = 0, i, k;
            for (i = 0; i < 361; i++) { if (g.B[i] == 1) sb++; else if (g.B[i] == 2) sw++; }
            bool[] done = new bool[361];
            for (i = 0; i < 361; i++)
            {
                if (done[i] || g.B[i] != 0) continue;
                bool tb = false, tw = false;
                int reg = 0;
                int[] stack = new int[361];
                int top = 0;
                stack[top++] = i; done[i] = true;
                while (top > 0)
                {
                    int p = stack[--top];
                    reg++;
                    int r = p / 19, c = p % 19;
                    for (k = 0; k < 4; k++)
                    {
                        int rr = r + GoDr[k], cc = c + GoDc[k];
                        if (rr < 0 || rr > 18 || cc < 0 || cc > 18) continue;
                        int n = rr * 19 + cc;
                        if (done[n]) continue;
                        if (g.B[n] == 0) { done[n] = true; stack[top++] = n; }
                        else if (g.B[n] == 1) tb = true;
                        else tw = true;
                    }
                }
                if (tb && !tw) sb += reg;
                else if (tw && !tb) sw += reg;
            }
            g.FB = sb;
            g.FW = sw + 6.5;
            g.Over = (g.FB >= g.FW) ? 1 : 2;
            if (g.Over == 1) g.BScore++; else g.WScore++;
        }

        private static string GoRole(GoGame g, string sessionId, string token)
        {
            if (!string.IsNullOrEmpty(token))
            {
                if (token == g.WToken) return "b";
                if (token == g.BToken) return "w";
                return null;
            }
            if (string.IsNullOrEmpty(sessionId)) return null;
            if (sessionId == g.WSession) return "b";
            if (sessionId == g.BSession) return "w";
            return null;
        }

        private static string GoStateJson(GoGame g, string role)
        {
            StringBuilder sb = new StringBuilder();
            sb.Append("{\"ok\":true,\"code\":\"").Append(g.Code).Append("\"");
            sb.Append(",\"count\":").Append(g.Count);
            if (role != null) sb.Append(",\"role\":\"").Append(role).Append("\"");
            int players = (g.WSession != null ? 1 : 0) + (g.BSession != null ? 1 : 0);
            sb.Append(",\"players\":").Append(players);
            sb.Append(",\"board\":[");
            for (int i = 0; i < 361; i++) { if (i > 0) sb.Append(","); sb.Append(g.B[i]); }
            sb.Append("]");
            sb.Append(",\"turn\":\"").Append(g.Turn).Append("\"");
            sb.Append(",\"passes\":").Append(g.Passes);
            sb.Append(",\"over\":").Append(g.Over);
            sb.Append(",\"wscore\":").Append(g.WScore).Append(",\"bscore\":").Append(g.BScore);
            sb.Append(",\"ko\":").Append(g.Ko);
            sb.Append(",\"lastto\":").Append(g.LastTo);
            sb.Append(",\"capsb\":").Append(g.CapB).Append(",\"capsw\":").Append(g.CapW);
            if (g.Over != 0)
            {
                sb.Append(",\"fb\":").Append(g.FB.ToString(System.Globalization.CultureInfo.InvariantCulture));
                sb.Append(",\"fw\":").Append(g.FW.ToString(System.Globalization.CultureInfo.InvariantCulture));
            }
            sb.Append(",\"chat\":[");
            for (int i = 0; i < g.Chat.Count; i++) { if (i > 0) sb.Append(","); sb.Append("\"").Append(JsonEsc(g.Chat[i])).Append("\""); }
            sb.Append("]}");
            return sb.ToString();
        }

        private string GoCreate(string sessionId, string token)
        {
            if (string.IsNullOrEmpty(sessionId))
                return "{\"ok\":false,\"err\":\"session unavailable\"}";
            lock (GoLock)
            {
                List<string> expired = new List<string>();
                DateTime cutoff = DateTime.Now.AddHours(-6);
                foreach (KeyValuePair<string, GoGame> kv in GoGames)
                    if (kv.Value.LastAccess < cutoff) expired.Add(kv.Key);
                for (int i = 0; i < expired.Count; i++) GoGames.Remove(expired[i]);

                string code;
                do
                {
                    StringBuilder sb = new StringBuilder();
                    string alpha = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
                    for (int i = 0; i < 6; i++) sb.Append(alpha[NetRnd.Next(alpha.Length)]);
                    code = sb.ToString();
                } while (GoGames.ContainsKey(code));

                GoGame g = new GoGame();
                g.Code = code;
                g.B = GoStartBoard();
                g.Turn = "b";
                g.Ko = -1; g.LastTo = -1;
                g.WSession = sessionId;
                g.WToken = token;
                g.LastAccess = DateTime.Now;
                GoGames[code] = g;
                return GoStateJson(g, "b");
            }
        }

        private string GoJoin(string code, string sessionId, string token)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (GoLock)
            {
                GoGame g = null;
                if (!GoGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                if (!string.IsNullOrEmpty(token))
                {
                    if (token == g.WToken) return GoStateJson(g, "b");
                    if (token == g.BToken) return GoStateJson(g, "w");
                    if (g.BToken == null)
                    {
                        g.BSession = sessionId;
                        g.BToken = token;
                        return GoStateJson(g, "w");
                    }
                    return "{\"ok\":false,\"err\":\"game is full\"}";
                }
                if (!string.IsNullOrEmpty(sessionId) && sessionId == g.WSession) return GoStateJson(g, "b");
                if (!string.IsNullOrEmpty(sessionId) && sessionId == g.BSession) return GoStateJson(g, "w");
                if (g.BSession == null && g.BToken == null)
                {
                    g.BSession = sessionId;
                    g.BToken = token;
                    return GoStateJson(g, "w");
                }
                return "{\"ok\":false,\"err\":\"game is full\"}";
            }
        }

        private string GoMoveOp(string code, string sessionId, string fromStr)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            int idx = -1;
            if (string.IsNullOrEmpty(fromStr) || !int.TryParse(fromStr, out idx) || idx < 0 || idx > 360)
                return "{\"ok\":false,\"err\":\"bad move\"}";
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (GoLock)
            {
                GoGame g = null;
                if (!GoGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                string role = GoRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                if (g.Over != 0) return "{\"ok\":false,\"err\":\"game is over\"}";
                if (g.Turn != role) return "{\"ok\":false,\"err\":\"not your turn\"}";
                int captured, newKo;
                int[] b2 = GoTryPlay(g, idx, out captured, out newKo);
                if (b2 == null) return "{\"ok\":false,\"err\":\"bad move\"}";
                g.B = b2;
                if (g.Turn == "b") g.CapW += captured; else g.CapB += captured;
                g.Ko = newKo;
                g.Passes = 0;
                g.LastTo = idx;
                g.Turn = (g.Turn == "b") ? "w" : "b";
                g.Count++;
                return GoStateJson(g, role);
            }
        }

        private string GoPassOp(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (GoLock)
            {
                GoGame g = null;
                if (!GoGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                string role = GoRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                if (g.Over != 0) return "{\"ok\":false,\"err\":\"game is over\"}";
                if (g.Turn != role) return "{\"ok\":false,\"err\":\"not your turn\"}";
                g.Passes++;
                g.LastTo = -1; g.Ko = -1;
                if (g.Passes >= 2) GoScore(g);
                else g.Turn = (g.Turn == "b") ? "w" : "b";
                g.Count++;
                return GoStateJson(g, role);
            }
        }

        private string GoPollOp(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (GoLock)
            {
                GoGame g = null;
                if (!GoGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                string role = GoRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                return GoStateJson(g, role);
            }
        }

        private string GoChatOp(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(sessionId)) return "{\"ok\":false,\"err\":\"no session\"}";
            lock (GoLock)
            {
                GoGame g = null;
                if (!GoGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                string role = GoRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                g.LastAccess = DateTime.Now;
                string text = (Request["text"] ?? "").Trim().Replace("\r", " ").Replace("\n", " ");
                if (text.Length == 0) return "{\"ok\":false,\"err\":\"empty\"}";
                if (text.Length > 300) text = text.Substring(0, 300);
                g.Chat.Add(g.ChatNext.ToString() + "|" + role + "|" + text);
                g.ChatNext++;
                if (g.Chat.Count > 200) g.Chat.RemoveRange(0, g.Chat.Count - 200);
                return "{\"ok\":true}";
            }
        }

        private string GoNewOp(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (GoLock)
            {
                GoGame g = null;
                if (!GoGames.TryGetValue(code, out g)) return "{\"ok\":false,\"err\":\"game not found\"}";
                string role = GoRole(g, sessionId, Request["ptok"]);
                if (role == null) return "{\"ok\":false,\"err\":\"not a player\"}";
                g.B = GoStartBoard();
                g.Turn = "b";
                g.Passes = 0;
                g.Over = 0;
                g.Ko = -1; g.LastTo = -1;
                g.CapB = 0; g.CapW = 0;
                g.FB = 0; g.FW = 0;
                g.Count++;
                g.LastAccess = DateTime.Now;
                return GoStateJson(g, role);
            }
        }

        private string NetCreate(string sessionId)
        {
            if (string.IsNullOrEmpty(sessionId))
                return "{\"ok\":false,\"err\":\"session unavailable\"}";

            lock (NetLock)
            {
                NetCleanup(DateTime.Now.AddHours(-6));

                string code;
                do
                {
                    StringBuilder sb = new StringBuilder();
                    string alpha = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
                    for (int i = 0; i < 6; i++) sb.Append(alpha[NetRnd.Next(alpha.Length)]);
                    code = sb.ToString();
                } while (NetGames.ContainsKey(code));

                NetGame g = new NetGame();
                g.Code = code;
                g.Board = StartBoard();
                g.Turn = 'w';
                g.CastleK = g.CastleQ = g.Castlek = g.Castleq = true;
                g.Ep = -1;
                g.LastFrom = -1; g.LastTo = -1;
                g.Over = 0;
                g.WSession = sessionId;
                g.LastAccess = DateTime.Now;
                NetGames[code] = g;

                return NetStateJson(g, "w");
            }
        }

        private string NetJoin(string code, string sessionId)
        {
            if (string.IsNullOrEmpty(sessionId))
                return "{\"ok\":false,\"err\":\"session unavailable\"}";
            code = (code ?? "").Trim().ToUpperInvariant();

            lock (NetLock)
            {
                NetGame g = null;                                 // C# 4.0: объявляем до вызова
                if (!NetGames.TryGetValue(code, out g))
                    return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;

                if (sessionId == g.WSession) return NetStateJson(g, "w");
                if (g.BSession == null || sessionId == g.BSession)
                {
                    g.BSession = sessionId;
                    return NetStateJson(g, "b");
                }
                return "{\"ok\":false,\"err\":\"game is full\"}";
            }
        }

        private string NetMoveOp(string code, string sessionId, string fromStr, string toStr, string promoStr)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            int from = 0, to = 0;                                 // C# 4.0: объявляем до вызова
            if (string.IsNullOrEmpty(fromStr) || string.IsNullOrEmpty(toStr) ||
                !int.TryParse(fromStr, out from) || !int.TryParse(toStr, out to) ||
                from < 0 || from > 63 || to < 0 || to > 63)
                return "{\"ok\":false,\"err\":\"bad move\"}";

            lock (NetLock)
            {
                NetGame g = null;
                if (!NetGames.TryGetValue(code, out g))
                    return "{\"ok\":false,\"err\":\"game not found\"}";

                string role = NetRole(g, sessionId);
                if (role == null)
                    return "{\"ok\":false,\"err\":\"not a player\"}";

                if (g.Over != 0) return NetStateJson(g, role); // партия окончена

                if (g.Turn != (role == "w" ? 'w' : 'b'))
                    return "{\"ok\":false,\"err\":\"not your turn\"}";

                NetMove mv = null;
                List<NetMove> legal = NetLegalMoves(g);
                for (int i = 0; i < legal.Count; i++)
                    if (legal[i].From == from && legal[i].To == to) { mv = legal[i]; break; }
                if (mv == null)
                    return "{\"ok\":false,\"err\":\"illegal move\"}";

                NetApplyInPlace(g, mv);

                g.Count++;
                g.LastFrom = mv.From; g.LastTo = mv.To;
                g.LastAccess = DateTime.Now;

                List<NetMove> next = NetLegalMoves(g);
                if (next.Count == 0)
                {
                    if (NetInCheck(g))
                    {
                        g.Over = (g.Turn == 'b') ? 1 : 2;
                        if (g.Turn == 'b') g.WScore++; else g.BScore++;
                    }
                    else
                    {
                        g.Over = 3;
                        g.DScore++;
                    }
                }
                return NetStateJson(g, role);
            }
        }

        private string NetPoll(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (NetLock)
            {
                NetGame g = null;
                if (!NetGames.TryGetValue(code, out g))
                    return "{\"ok\":false,\"err\":\"game not found\"}";
                g.LastAccess = DateTime.Now;
                return NetStateJson(g, NetRole(g, sessionId) ?? "");
            }
        }

        private string NetResetScore(string code, string sessionId)
        {
            code = (code ?? "").Trim().ToUpperInvariant();
            lock (NetLock)
            {
                NetGame g = null;
                if (!NetGames.TryGetValue(code, out g))
                    return "{\"ok\":false,\"err\":\"game not found\"}";
                g.WScore = 0; g.DScore = 0; g.BScore = 0;
                g.LastAccess = DateTime.Now;
                return NetStateJson(g, NetRole(g, sessionId) ?? "");
            }
        }

        private string NetStateJson(NetGame g, string role)
        {
            StringBuilder sb = new StringBuilder();
            sb.Append("{\"ok\":true");
            sb.Append(",\"code\":\"").Append(g.Code).Append("\"");
            sb.Append(",\"role\":\"").Append(role == null ? "" : role).Append("\"");
            sb.Append(",\"count\":").Append(g.Count);
            sb.Append(",\"board\":\"").Append(new string(g.Board)).Append("\"");
            sb.Append(",\"turn\":\"").Append(g.Turn).Append("\"");
            sb.Append(",\"castle\":\"").Append(CastleString(g)).Append("\"");
            sb.Append(",\"ep\":").Append(g.Ep);
            sb.Append(",\"lastFrom\":").Append(g.LastFrom);
            sb.Append(",\"lastTo\":").Append(g.LastTo);
            sb.Append(",\"over\":").Append(g.Over);
            sb.Append(",\"wscore\":").Append(g.WScore);
            sb.Append(",\"dscore\":").Append(g.DScore);
            sb.Append(",\"bscore\":").Append(g.BScore);
            int players = 0;
            if (g.WSession != null) players++;
            if (g.BSession != null) players++;
            sb.Append(",\"players\":").Append(players);
            int seen = (role == "w") ? g.ChatSeenW : (role == "b") ? g.ChatSeenB : (g.ChatNext - 1);
            sb.Append(",\"chatFrom\":").Append(seen);
            sb.Append(",\"chat\":[");
            bool chatFirst = true;
            int maxChatId = seen;
            foreach (string line in g.Chat)
            {
                int sep = line.IndexOf('|');
                if (sep <= 0) continue;
                int cid = 0;                                   // C# 4.0: объявляем до вызова
                if (!int.TryParse(line.Substring(0, sep), out cid)) continue;
                if (cid > maxChatId) maxChatId = cid;
                if (cid <= seen) continue;
                if (!chatFirst) sb.Append(",");
                chatFirst = false;
                sb.Append("\"").Append(JsonEsc(line)).Append("\"");
            }
            sb.Append("]");
            if (role == "w") g.ChatSeenW = maxChatId; else if (role == "b") g.ChatSeenB = maxChatId;
            sb.Append("}");
            return sb.ToString();
        }

        private static string CastleString(NetGame g)
        {
            StringBuilder sb = new StringBuilder();
            if (g.CastleK) sb.Append('K');
            if (g.CastleQ) sb.Append('Q');
            if (g.Castlek) sb.Append('k');
            if (g.Castleq) sb.Append('q');
            return sb.ToString();
        }

        private static string JsonEsc(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < s.Length; i++)
            {
                char c = s[i];
                if (c == '"' || c == '\\') { sb.Append('\\'); sb.Append(c); }
                else if (c == '\n') sb.Append("\\n");
                else if (c == '\r') sb.Append("\\r");
                else if (c == '\t') sb.Append("\\t");
                else if (c < ' ') sb.Append("\\u").Append(((int)c).ToString("x4"));
                else sb.Append(c);
            }
            return sb.ToString();
        }

        // ---------- шахматный движок (зеркало клиентского) ----------

        private static char[] StartBoard()
        {
            char[] b = new char[64];
            for (int i = 0; i < 64; i++) b[i] = '.';
            string back = "rnbqkbnr";
            for (int c = 0; c < 8; c++)
            {
                b[c] = back[c];
                b[8 + c] = 'p';
                b[48 + c] = 'P';
                b[56 + c] = char.ToUpper(back[c]);
            }
            return b;
        }

        private static NetGame NetClone(NetGame s)
        {
            NetGame n = new NetGame();
            n.Board = (char[])s.Board.Clone();
            n.Turn = s.Turn;
            n.CastleK = s.CastleK; n.CastleQ = s.CastleQ; n.Castlek = s.Castlek; n.Castleq = s.Castleq;
            n.Ep = s.Ep;
            return n;
        }

        private static void NetApplyInPlace(NetGame s, NetMove m)
        {
            char[] b = s.Board;
            char p = b[m.From];
            b[m.To] = m.Promo ? (s.Turn == 'w' ? 'Q' : 'q') : p;
            b[m.From] = '.';
            if (m.EpCapture) b[m.To + (s.Turn == 'w' ? 8 : -8)] = '.';
            if (m.Castle == 'K') { b[61] = b[63]; b[63] = '.'; }
            if (m.Castle == 'Q') { b[59] = b[56]; b[56] = '.'; }
            if (m.Castle == 'k') { b[5] = b[7]; b[7] = '.'; }
            if (m.Castle == 'q') { b[3] = b[0]; b[0] = '.'; }
            s.Ep = m.Dbl ? (m.From + m.To) / 2 : -1;
            if (p == 'K') { s.CastleK = false; s.CastleQ = false; }
            if (p == 'k') { s.Castlek = false; s.Castleq = false; }
            if (m.From == 63 || m.To == 63) s.CastleK = false;
            if (m.From == 56 || m.To == 56) s.CastleQ = false;
            if (m.From == 7 || m.To == 7) s.Castlek = false;
            if (m.From == 0 || m.To == 0) s.Castleq = false;
            s.Turn = s.Turn == 'w' ? 'b' : 'w';
        }

        private static void AddMove(List<NetMove> list, int from, int to, bool promo, bool ep, bool dbl, char castle)
        {
            NetMove m = new NetMove();
            m.From = from; m.To = to; m.Promo = promo; m.EpCapture = ep; m.Dbl = dbl; m.Castle = castle;
            list.Add(m);
        }

        private static bool NetAttacked(char[] b, int t, char byColor)
        {
            if (t < 0) return false;
            bool white = byColor == 'w';
            int tr = t / 8, tc = t % 8;

            int pr = white ? tr + 1 : tr - 1;
            for (int i = -1; i <= 1; i += 2)
            {
                int c = tc + i;
                if (pr >= 0 && pr < 8 && c >= 0 && c < 8)
                {
                    char p = b[pr * 8 + c];
                    if (p != '.' && char.IsUpper(p) == white && char.ToLowerInvariant(p) == 'p') return true;
                }
            }
            for (int i = 0; i < 8; i++)
            {
                int r = tr + KN_OFF[i, 0], c = tc + KN_OFF[i, 1];
                if (r < 0 || r > 7 || c < 0 || c > 7) continue;
                char p = b[r * 8 + c];
                if (p != '.' && char.IsUpper(p) == white && char.ToLowerInvariant(p) == 'n') return true;
            }
            for (int i = 0; i < 8; i++)
            {
                int r = tr + ALL8_OFF[i, 0], c = tc + ALL8_OFF[i, 1];
                if (r < 0 || r > 7 || c < 0 || c > 7) continue;
                char p = b[r * 8 + c];
                if (p != '.' && char.IsUpper(p) == white && char.ToLowerInvariant(p) == 'k') return true;
            }
            char[] rayPieces = { 'b', 'q', 'r', 'q' };
            int[, ,] rays = new int[2, 4, 2]; // [0]=DIAG (b,q), [1]=ORTH (r,q)
            rays[0, 0, 0] = -1; rays[0, 0, 1] = -1;
            rays[0, 1, 0] = -1; rays[0, 1, 1] = 1;
            rays[0, 2, 0] = 1; rays[0, 2, 1] = -1;
            rays[0, 3, 0] = 1; rays[0, 3, 1] = 1;
            rays[1, 0, 0] = -1; rays[1, 0, 1] = 0;
            rays[1, 1, 0] = 1; rays[1, 1, 1] = 0;
            rays[1, 2, 0] = 0; rays[1, 2, 1] = -1;
            rays[1, 3, 0] = 0; rays[1, 3, 1] = 1;
            int[,] rayDir = { { 0, 0 }, { 0, 1 }, { 1, 0 }, { 1, 1 } }; // 4 направления: diag, diag, orth, orth
            for (int i = 0; i < 4; i++)
            {
                int setIdx = (i == 0 || i == 1) ? 0 : 1;
                for (int d = 0; d < 4; d++)
                {
                    int r = tr + rays[setIdx, d, 0], c = tc + rays[setIdx, d, 1];
                    while (r >= 0 && r < 8 && c >= 0 && c < 8)
                    {
                        char p = b[r * 8 + c];
                        if (p != '.')
                        {
                            if (char.IsUpper(p) == white && char.ToLowerInvariant(p) == rayPieces[i]) return true;
                            break;
                        }
                        r += rays[setIdx, d, 0]; c += rays[setIdx, d, 1];
                    }
                }
            }
            return false;
        }

        private static int NetKingPos(char[] b, bool white)
        {
            char k = white ? 'K' : 'k';
            for (int i = 0; i < 64; i++) if (b[i] == k) return i;
            return -1;
        }

        private static bool NetInCheck(NetGame s)
        {
            bool white = s.Turn == 'w';
            return NetAttacked(s.Board, NetKingPos(s.Board, white), white ? 'b' : 'w');
        }

        private static List<NetMove> NetPseudoMoves(NetGame s)
        {
            List<NetMove> moves = new List<NetMove>();
            char[] b = s.Board;
            bool white = s.Turn == 'w';
            for (int from = 0; from < 64; from++)
            {
                char p = b[from];
                if (p == '.' || char.IsUpper(p) != white) continue;
                char pt = char.ToLowerInvariant(p);
                int r = from / 8, c = from % 8;

                if (pt == 'p')
                {
                    int dir = white ? -1 : 1;
                    int startRow = white ? 6 : 1;
                    int promoRow = white ? 0 : 7;
                    int r1 = r + dir;
                    if (r1 >= 0 && r1 < 8 && b[r1 * 8 + c] == '.')
                    {
                        AddMove(moves, from, r1 * 8 + c, r1 == promoRow, false, false, '\0');
                        if (r == startRow && b[(r + 2 * dir) * 8 + c] == '.')
                            AddMove(moves, from, (r + 2 * dir) * 8 + c, false, false, true, '\0');
                    }
                    for (int i = -1; i <= 1; i += 2)
                    {
                        int c1 = c + i;
                        if (c1 < 0 || c1 > 7 || r1 < 0 || r1 > 7) continue;
                        int t = r1 * 8 + c1;
                        char q = b[t];
                        if (q != '.' && char.IsUpper(q) != white)
                            AddMove(moves, from, t, r1 == promoRow, false, false, '\0');
                        else if (q == '.' && t == s.Ep)
                            AddMove(moves, from, t, false, true, false, '\0');
                    }
                }
                else if (pt == 'n' || pt == 'k')
                {
                    int[,] offs = (pt == 'n') ? KN_OFF : ALL8_OFF;
                    for (int i = 0; i < 8; i++)
                    {
                        int r1 = r + offs[i, 0], c1 = c + offs[i, 1];
                        if (r1 < 0 || r1 > 7 || c1 < 0 || c1 > 7) continue;
                        int t = r1 * 8 + c1;
                        char q = b[t];
                        if (q == '.' || char.IsUpper(q) != white)
                            AddMove(moves, from, t, false, false, false, '\0');
                    }
                    if (pt == 'k')
                    {
                        if (white)
                        {
                            if (s.CastleK && b[61] == '.' && b[62] == '.' && b[63] == 'R' &&
                                !NetAttacked(b, 60, 'b') && !NetAttacked(b, 61, 'b') && !NetAttacked(b, 62, 'b'))
                                AddMove(moves, 60, 62, false, false, false, 'K');
                            if (s.CastleQ && b[59] == '.' && b[58] == '.' && b[57] == '.' && b[56] == 'R' &&
                                !NetAttacked(b, 60, 'b') && !NetAttacked(b, 59, 'b') && !NetAttacked(b, 58, 'b'))
                                AddMove(moves, 60, 58, false, false, false, 'Q');
                        }
                        else
                        {
                            if (s.Castlek && b[5] == '.' && b[6] == '.' && b[7] == 'r' &&
                                !NetAttacked(b, 4, 'w') && !NetAttacked(b, 5, 'w') && !NetAttacked(b, 6, 'w'))
                                AddMove(moves, 4, 6, false, false, false, 'k');
                            if (s.Castleq && b[3] == '.' && b[2] == '.' && b[1] == '.' && b[0] == 'r' &&
                                !NetAttacked(b, 4, 'w') && !NetAttacked(b, 3, 'w') && !NetAttacked(b, 2, 'w'))
                                AddMove(moves, 4, 2, false, false, false, 'q');
                        }
                    }
                }
                else
                {
                    int[,] dirs = (pt == 'b') ? DIAG_OFF : (pt == 'r') ? ORTH_OFF : ALL8_OFF;
                    int dc = (pt == 'b') ? 4 : (pt == 'r') ? 4 : 8;
                    for (int i = 0; i < dc; i++)
                    {
                        int r1 = r + dirs[i, 0], c1 = c + dirs[i, 1];
                        while (r1 >= 0 && r1 < 8 && c1 >= 0 && c1 < 8)
                        {
                            int t = r1 * 8 + c1;
                            char q = b[t];
                            if (q == '.') AddMove(moves, from, t, false, false, false, '\0');
                            else
                            {
                                if (char.IsUpper(q) != white) AddMove(moves, from, t, false, false, false, '\0');
                                break;
                            }
                            r1 += dirs[i, 0]; c1 += dirs[i, 1];
                        }
                    }
                }
            }
            return moves;
        }

        private static List<NetMove> NetLegalMoves(NetGame s)
        {
            List<NetMove> res = new List<NetMove>();
            List<NetMove> ms = NetPseudoMoves(s);
            for (int i = 0; i < ms.Count; i++)
            {
                NetGame n = NetClone(s);
                NetApplyInPlace(n, ms[i]);
                if (!NetAttacked(n.Board, NetKingPos(n.Board, s.Turn == 'w'), s.Turn == 'w' ? 'b' : 'w'))
                    res.Add(ms[i]);
            }
            return res;
        }
    }
}
