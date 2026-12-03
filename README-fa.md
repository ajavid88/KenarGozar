# Kenargozar — افزونه آزمون عمیق IP

این بسته برای ساختار فعلی مخزن `kiomarzsss/kscanner` و فایل `src/pages/index.tsx` که کاربر ارائه کرده، تنظیم شده است. نصب‌کننده بر اساس نشانه‌های متنی داخل کد عمل می‌کند، نه شماره خط ثابت.

## نصب در Fedora

فایل ZIP را در پوشه ریشه پروژه استخراج کن. اگر پروژه فعلاً در `~/developer/json/kscanner` است:

```bash
cd ~/developer/json/kscanner
unzip -o ~/developer/json/kenargozar-addon-v3.zip -d .
chmod +x apply-kenargozar.sh
./apply-kenargozar.sh
```

در صورت ذخیره ZIP در مسیر دیگری، مسیر دستور `unzip` را عوض کن. اگر ZIP را قبلاً در پوشه ریشه پروژه استخراج کرده‌ای، فقط این‌ها کافی است:

```bash
cd ~/developer/json/kscanner
chmod +x apply-kenargozar.sh
./apply-kenargozar.sh
```

بعد از پیام موفقیت:

```bash
npm ci
npm run build
```

## عملکرد

- اسکنر اصلی دست‌نخورده باقی می‌ماند.
- کنار خروجی CSV، آیکون DocumentText برای دانلود تست محلی اضافه می‌شود.
- فایل دانلودی روی Fedora اجرا می‌شود و Ping، TCP 443، TLS با SNI، اعتبار گواهی، HTTPS و HTTP را برای IPهای پیدا‌شده آزمایش می‌کند.
- SNI و HTTP Host به‌صورت مستقل از کاربر پرسیده می‌شوند.
- گزارش TXT، CSV و HTML تولید می‌شود.
- نام پکیج و عنوان برنامه به Kenargozar تغییر می‌کند.

توجه: نصب‌کننده کد منبع را تغییر می‌دهد، اما چیزی را روی GitHub یا Render/Vercel منتشر نمی‌کند. قبل از commit یا deploy، خروجی build را بررسی کن.
