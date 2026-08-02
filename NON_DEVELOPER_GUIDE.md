# SwiftXchange — A Non-Developer's Guide

This guide explains what SwiftXchange is, what it does, and how it works — in plain English, without assuming you write code.

**A note on accuracy.** Everything below was written by reading the app's actual source code, not its other documentation. Where the app's `README.md` and `TECHNICAL_GUIDE.md` disagree with what the code does, this guide follows the code and says so. Where a feature looks finished but isn't, this guide says that too.

---

## Contents

1. [What SwiftXchange is](#1-what-swiftxchange-is)
2. [What it can do](#2-what-it-can-do)
3. [The three screens](#3-the-three-screens)
4. [Where the exchange rates come from](#4-where-the-exchange-rates-come-from)
5. [How a conversion actually works](#5-how-a-conversion-actually-works)
6. [Your data and your privacy](#6-your-data-and-your-privacy)
7. [How the app is built](#7-how-the-app-is-built)
8. [Testing and quality](#8-testing-and-quality)
9. [What's finished and what isn't](#9-whats-finished-and-what-isnt)
10. [Questions people ask](#10-questions-people-ask)
11. [Glossary](#11-glossary)

---

## 1. What SwiftXchange is

SwiftXchange is a mobile currency converter. You choose two currencies, enter an amount, and it tells you what that amount is worth in the other currency using rates pulled from the internet.

It is a **student/portfolio project**, version 1.0.0, built with Flutter. It is not a commercial product, it is not affiliated with any bank or financial institution, and it does not move money. It shows you numbers; it does not execute trades or transfers.

**Who it's for:** travellers estimating costs, freelancers paid in foreign currencies, anyone who wants to see how a currency has moved over the last few months.

---

## 2. What it can do

| Feature | What it does | Status |
|---|---|---|
| **Live conversion** | Converts between any two of its 43 supported currencies using current rates | Working |
| **Currency picker** | A searchable list — type a code (`GBP`) or a name (`Pound`) to filter. Four currencies appear under a "Popular" heading | Working |
| **Swap** | One tap reverses the two currencies | Working |
| **Conversion history** | Saves conversions you choose to save, grouped into Today / Yesterday / Older | Working |
| **History search** | Filter saved conversions by currency code or amount | Working |
| **Delete** | Swipe a record sideways to remove it, or clear everything (with a confirmation prompt) | Working |
| **Trend chart** | A line chart of how a rate moved over 7, 30, 90 or 365 days | Working |
| **Light & dark themes** | Toggle in Settings; your choice is remembered next time you open the app | Working |
| **Market rates table** | Shows a "buy", "sell" and "interbank mid" price | **Partly simulated** — see §9 |
| **Market sentiment** | Labels the trend Bullish or Bearish | **Very simplistic** — see §9 |
| **Set Rate Alert** | A button on the Trends screen | **Not implemented** — see §9 |

**Supported currencies: 43.** (The project's README says 41. The code defines 43. The code is correct.)

---

## 3. The three screens

You move between them using the bar at the bottom: **Converter**, **History**, **Trends**.

### Converter

The main screen, and where the app opens. It starts pre-filled with **USD → EUR** and an amount of **1**.

What's on it, top to bottom:

- An amount box (hint text `0.00`)
- A pill showing the current rate
- A circular swap button
- The "from" and "to" currency cards, each with a flag — tap either to open the picker
- **The result card** — a large, dedicated area that shows one of four things: a loading spinner, an error message, the converted amount, or a prompt to enter an amount
- A **Market Rates** table: Our Buy Price, Our Sell Price, Interbank Mid
- A **Convert** button, which saves the conversion to your history and confirms with a brief message

The result updates on its own as you type. The Convert button's job is to *save*, not to calculate.

### History

Your saved conversions, newest first, under **Today**, **Yesterday** and **Older** headings.

- Tap the search icon to filter as you type
- Swipe a record to delete it
- Tap the delete icon to clear everything — you'll be asked to confirm first
- If you have nothing saved, you'll see "No conversions yet"
- A **Weekly Volume** strip shows which days of the week you were active

History is stored on your phone, so it loads instantly and works without internet.

### Trends

A chart of one currency pair over time.

- **Period chips** — 7D, 30D, 90D, 1Y
- **The chart** — a curved line with a soft gradient beneath it, tappable for values
- **High and low** for the selected window
- **Market Sentiment** — Bullish or Bearish
- **Set Rate Alert** — a button that does not yet do anything (§9)
- A **settings gear** in the corner, which opens a dialog with the app version and the **Dark Mode** switch

The pair shown here is fixed at USD/EUR in the current version.

---

## 4. Where the exchange rates come from

**This is the part the project's other documentation gets wrong.** The README describes a single source. The app actually uses two, for two different jobs.

### For today's rates: a CDN-hosted currency API, with a backup

The app first asks a free, open-source rate service delivered over **jsDelivr**, a content delivery network. Because a CDN caches data on servers around the world, this is usually fast.

If that request fails for any reason, the app **automatically retries against a mirror** at a different address. You never see this happen — the fallback is silent, and it's the same data.

This matters: a converter that depends on one endpoint shows a blank screen the moment that endpoint has a bad day. This one has a second door.

### For the trend chart: Frankfurter

Historical data comes from **Frankfurter**, version 2 of its API, which sources its numbers from **European Central Bank** reference rates. It's used here because it can return a whole date range in one request, which is exactly what a chart needs.

### Both are free

No API key, no account, no charge, no usage limits. The app connects to only **four approved web addresses** and refuses to connect anywhere else.

---

## 5. How a conversion actually works

Say you type `100` with USD → EUR selected:

1. **You type.** Each keystroke is passed to the app's logic.
2. **The app waits 0.3 seconds.** Typing "100" is three separate keystrokes. Rather than fetch a rate three times, the app waits until you pause. This is called *debouncing*, and it's why the app doesn't hammer the rate service.
3. **It checks your input.** Amounts above a quadrillion are ignored. Currency codes must be exactly three capital letters.
4. **It fetches the rate.** Primary source first, mirror if that fails.
5. **It checks the response.** If the server returns an error, or sends something that isn't the expected data format, the app rejects it rather than trying to read it.
6. **It multiplies.** `100 × 0.92 = 92.00`
7. **The screen updates.** The result card redraws with the new figure.

If anything in steps 4–5 goes wrong, you get a readable message — "Failed to fetch rate. Check your connection." or "This currency pair is not supported." — rather than a crash or a silent zero.

---

## 6. Your data and your privacy

### What is stored

Two things, both **only on your phone**:

- Your saved conversions
- Whether you prefer light or dark mode

### What is not stored

No account, no email, no name, no location, no contacts, no analytics, no advertising identifiers. The app has no server of its own, so there is nowhere for your data to be sent.

### How it's protected

Your conversion history is **encrypted with AES-256** — the same class of encryption used to protect financial and government data. The encryption key is generated on your device the first time you open the app, using a cryptographically secure random generator, and is kept in a separate storage compartment from the data itself. It is never transmitted anywhere.

### Network protections

- The app will only talk to **four specific web addresses**. Any attempt to reach a different one is blocked before a connection opens.
- Connections with **invalid security certificates are rejected**.
- Responses that aren't in the expected format are discarded rather than parsed.

**One honest caveat.** There is a component in the code named `PinnedHttpClient`. The name suggests "certificate pinning" — a strict technique that ties the app to one specific certificate. It does not actually do that. It enforces the address allowlist and rejects bad certificates, which is real protection, but it is not pinning. Also, if its hardened path hits an error, it falls back to an ordinary connection. For a project of this type that's acceptable; for a real banking app it would not be.

### If you uninstall

Your history is deleted with the app. There's no backup and no way to recover it.

---

## 7. How the app is built

You don't need this section to use the app, but it explains why the app behaves the way it does.

### One codebase, several platforms

SwiftXchange is written in **Flutter**, Google's app-building framework. One set of code produces an Android app, an iPhone app, a web version and a Windows version. That's why the app looks and behaves identically wherever you run it.

### Four layers

The code is organised into four levels, each allowed to talk only to the one below it:

| Layer | Role | Analogy |
|---|---|---|
| **Screens** | Draw things and register taps. Perform no calculations. | The waiter |
| **ViewModels** | Hold the app's current state and all the logic | The manager |
| **Repositories** | The single authority on where data comes from | The librarian |
| **Services** | Talk to the internet and to disk storage | The courier |

**Why bother?** Three practical consequences:

- The rate provider was changed without touching a single screen. Only the bottom layer knew.
- Most of the app can be tested without ever opening it, because the logic is separable from the display.
- Saving a conversion on the Converter screen shows up on the History screen with no direct link between them — both read from the same shared state.

### The parts list

| Component | What it's for |
|---|---|
| `provider` | Keeps all screens looking at the same data |
| `hive` | The on-device encrypted database |
| `http` | Fetching rates over the internet |
| `fl_chart` | Drawing the trend chart |
| `intl` | Formatting dates and numbers for your region |
| `uuid` | Giving each saved conversion a unique identifier |

---

## 8. Testing and quality

Automated tests are small programs that check the app still works after every change — a quality inspector that never gets bored.

SwiftXchange has **64 automated tests**:

| Kind | Count | What it checks |
|---|---|---|
| **Unit** | 38 | The logic — calculations, saving, deleting, and every way things can fail |
| **Widget** | 22 | Each screen displays the right things in the right state |
| **Integration** | 4 | The whole app, running on a real device, from typing to saved result |

*(The README says "60 tests" — that count leaves out the 4 integration tests.)*

### The gate every change must pass

The project uses **continuous integration**: every proposed change automatically runs through five checks before it can be accepted.

1. Formatting is consistent
2. Static analysis finds no issues — currently **zero**
3. All tests pass
4. The Android app builds
5. The iPhone app builds

If any step fails, the change is rejected. Additionally, a bot opens a weekly pull request whenever any of the app's building blocks release an update, so nothing silently falls behind.

---

## 9. What's finished and what isn't

The app presents a few things as though they were live market data. They aren't. Here is the honest accounting.

### Buy and Sell prices are simulated

The Market Rates table on the Converter screen shows three numbers. Only one is real.

- **Interbank Mid** — genuine. This is the actual fetched rate.
- **Our Buy Price** — the real rate multiplied by **1.012**
- **Our Sell Price** — the real rate multiplied by **0.988**

That fixed ±1.2% margin is hardcoded. It illustrates what a currency spread looks like; it is not a quote from anyone, and no institution will trade with you at those numbers. The italic caption "Live precision pricing enabled" underneath is decorative text, not a statement of fact.

### "Set Rate Alert" does nothing

The button on the Trends screen is fully styled and responds to taps, but all it does is display the message *"Rate alerts coming soon!"*. There is no alert storage, no background monitoring and no notification system in the app. **You will not be notified of anything.**

### Market Sentiment is a two-point comparison

"Bullish" or "Bearish" is decided by comparing the last value in the chart to the first value. That's the whole calculation. It ignores volatility, direction changes in between, and how large the move was. A currency that fell sharply and recovered by a hair still reads Bullish. Treat it as a rough indicator, not analysis.

### Conversions need internet

Your history works offline, but rates are never cached. If you lose connectivity, the app shows an error instead of the last known rate. Caching would be a genuine improvement.

### The trend pair is fixed

The Trends screen always shows USD/EUR. You can change the time period, but not the currency pair.

### The other documentation is out of date

`README.md` and `TECHNICAL_GUIDE.md` describe the rate source incorrectly, and give the currency count as 41 rather than 43. They were written against an earlier version and haven't kept pace with the code.

---

## 10. Questions people ask

**Is it free?**
Yes. No purchase, no subscription, no ads, no account.

**Why is my bank's rate different?**
Banks add a margin. SwiftXchange shows you (in the Interbank Mid row) roughly the wholesale rate banks use between themselves. Your bank's customer rate includes their profit on top. Comparing the two tells you what the convenience is costing you.

**Are the rates live to the second?**
No. They're refreshed when you convert, and the underlying sources publish periodically — ECB reference rates in particular are published once per working day. This is fine for estimating and planning. It is not a trading feed.

**Which currencies are supported?**
43, covering the majors (USD, EUR, GBP, JPY), commonwealth and Asian currencies, and several African currencies including GHS.

**Can I export my history?**
Not currently. You can view, search and delete it inside the app.

**Does it work offline?**
History does. New conversions and the trend chart don't.

**Is my data sent anywhere?**
No. There is no server. The only network traffic is fetching public exchange rates, and those requests contain nothing about you.

**Can I trust it for a large transaction?**
Use it to estimate. For anything financially significant, confirm the rate with the institution actually handling your money — particularly given that the buy/sell figures shown are illustrative rather than real.

---

## 11. Glossary

| Term | Meaning |
|---|---|
| **AES-256** | A strong, widely trusted encryption standard |
| **API** | A way for one program to request data from another over the internet |
| **CDN** | A network of servers spread worldwide that delivers data from whichever is nearest to you |
| **Debouncing** | Waiting for a brief pause in typing before acting, so one intention causes one request |
| **ECB** | European Central Bank — the source of the historical rates |
| **Fallback** | A backup option used automatically when the first choice fails |
| **Flutter** | Google's framework for building one app that runs on many platforms |
| **Interbank rate** | The wholesale rate banks use between themselves, before any customer margin |
| **Spread** | The gap between a buy price and a sell price — where an exchange service makes its money |
| **State** | The app's memory of what's currently happening: which currencies, what amount, whether it's loading |

---

*Written from source code inspection of SwiftXchange v1.0.0+1. Where this guide and the project's README disagree, this guide reflects the code as it actually ships.*
