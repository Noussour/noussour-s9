# Practical Lab 3: Introduction to OWASP Juice Shop

**Course:** Securite de Logiciel, USTHB  
**Student:** Benalia Mohamed, ID 31520920

## Objective

Install OWASP Juice Shop with Docker, register and log in as a new user, explore the application, and find the hidden *Score Board* page. Juice Shop will be used again in the next labs.

## Environment

| Item | Value |
|---|---|
| Host OS | Windows 11 Home |
| Docker | Docker Desktop, engine 27.3.1 (WSL 2 backend) |
| Image | `bkimminich/juice-shop:latest` (526 MB, digest `sha256:bf5cb003...148f`) |
| Juice Shop version | 20.5.0 |
| Browser | Microsoft Edge |
| URL | http://localhost:3000 |

**What is OWASP Juice Shop?** It is an online juice store, written in Node.js, Express and Angular, that contains a large number of intentional security vulnerabilities. It covers the whole OWASP Top 10 and more, and it ships with a built-in score board that tracks solved challenges. Its purpose is training, so it must only be run locally and never be exposed to a network.

---

## 1. Install Juice Shop via Docker

### 1.1 Pull the image

```
docker pull bkimminich/juice-shop
```

This downloads the latest image from Docker Hub. `docker images` confirms it is stored locally.

![docker pull bkimminich/juice-shop](screenshots/01-docker-pull.jpg)

### 1.2 Run the container

```
docker run --rm -p 3000:3000 bkimminich/juice-shop
```

| Option | Meaning |
|---|---|
| `--rm` | Delete the container when it stops. Juice Shop resets to a clean state on every start, so no data is kept. |
| `-p 3000:3000` | Publish container port 3000 on host port 3000 so that the browser can reach the app. |

During startup the server runs its self-checks (Node.js version, required files, port 3000 free, dependencies) and ends with `Server listening on port 3000`. `docker ps` shows the container running with port mapping `0.0.0.0:3000->3000/tcp`.

The startup log also shows a few warnings: the Web3 challenges need an `ALCHEMY_API_KEY`, and the chatbot (LLM) challenges need a local LLM at `localhost:11434`. These warnings only affect those optional challenges and do not stop the application.

![docker run and docker ps](screenshots/02-docker-run.jpg)

### 1.3 Browse to http://localhost:3000

The home page shows the *All Products* list, as expected in the lab handout. On the first visit a **Welcome banner** introduces the project and a **cookie banner** appears. Both were dismissed.

![First visit: welcome banner and cookie message](screenshots/03-home-welcome-banner.jpg)

![Juice Shop home page: All Products](screenshots/04-home-all-products.jpg)

---

## 2. Register a new account

Path: **Account → Login → "Not yet a customer?"**

![Account menu → Login](screenshots/05-account-menu-login.jpg)

![Login page with the "Not yet a customer?" link](screenshots/06-login-not-yet-a-customer.jpg)

The *User Registration* form was filled in with these values:

| Field | Value |
|---|---|
| Email | `mohamed.benalia@juice-sh.op` |
| Password / Repeat Password | `Usthb-Lab3!2026` (lab-only test account; the form requires 5 to 40 characters) |
| Security Question | *Your eldest siblings middle name?* |
| Answer | `Benalia` |

![User Registration form filled in](screenshots/07-registration-form.jpg)

After clicking **Register**, the application redirects to the login page with the message **"Registration completed successfully. You can now log in."**

![Registration completed successfully](screenshots/08-registration-success.jpg)

---

## 3. Log in as the new user

The new email and password were entered on the login page, followed by **Log in**.

![Login with the new account](screenshots/09-login-new-user.jpg)

The login succeeded: the app returned to the product list, and the **Account** menu now shows the user's email along with *Orders & Payment*, *Privacy & Security* and *Logout*.

![Logged in: the account menu shows mohamed.benalia@juice-sh.op](screenshots/10-logged-in.jpg)

---

## 4. Explore the application

| Feature | What was observed |
|---|---|
| **Product details** | Clicking a product opens a dialog with its picture, description, price, the existing reviews and a *Write a review* form. |
| **Search** | The magnifier icon opens a search bar. Searching `apple` returns *Apple Juice*, *Apple Pomace* and *Pineapple Juice*. The search term appears again in the page as "Search Results - apple". |
| **Basket** | *Add to Basket* puts a product in the basket; the counter on the *Your Basket* icon goes to 1. The basket page lists the items, the quantity controls, the total price and *Checkout*. |
| **Side menu** | Links to *Customer Feedback*, *Complaint*, *AI Chat*, *About Us*, *Photo Wall*, *Deluxe Membership*, *Help getting started* and *GitHub*, plus the version (v20.5.0). **There is no link to the Score Board.** |
| **About Us** | Corporate text, a link to the terms of use and a carousel of customer feedback. |
| **Account menu** | *Orders & Payment* (order history, addresses, payment options, wallet) and *Privacy & Security* (change password, 2FA, passkeys, data export). |

![Product details dialog](screenshots/11-explore-product-details.jpg)

![Search for "apple"](screenshots/12-explore-search.jpg)

![Basket with one item](screenshots/13-explore-basket.jpg)

![Side menu: no Score Board link](screenshots/14-side-menu-no-score-board.jpg)

![About Us page](screenshots/15-explore-about-us.jpg)

---

## 5. Find the hidden page: Score Board

### 5.1 Method

The Score Board is not linked anywhere in the visible menus. Juice Shop is an Angular **single-page application**, though: every route of the client is defined in the JavaScript bundle `main.js`, which the browser downloads and anyone can read. This is the same as opening the browser developer tools (F12 → *Sources* → `main.js`) and searching for "score".

1. Download `main.js` (about 1.27 MB) from the application.
2. List all client-side routes, which appear in the form ``path:`...` ``. Out of 34 routes, one is called **`score-board`**.
3. Search for `score-board` in the code. The side-menu template contains a `mat-list-item` with `routerLink` `/score-board` and `aria-label` "Open score-board". The link is present in the code but is not displayed, because it is shown only under a condition.

![Searching main.js: the score-board route and its hidden menu link](screenshots/16-score-board-route-in-main-js.jpg)

Angular uses hash-based routing (`/#/...`), as other pages show (for example `/#/login` and `/#/search`), so the hidden page's address is:

**http://localhost:3000/#/score-board**

### 5.2 Result

Opening this URL displays the Score Board, and the application shows the notification:

> **You successfully solved a challenge: Score Board (Find the carefully hidden 'Score Board' page.)**

The counters change to **1 / 192 challenges solved**, and in the challenge list *Score Board* (category *Miscellaneous*, difficulty 1 star) is marked as solved (green). The API `/api/Challenges/?name=Score Board` confirms `"solved": true`.

![Score Board found: challenge solved notification](screenshots/17-score-board-found.jpg)

![Score Board challenge list: "Score Board" solved](screenshots/18-score-board-challenges.jpg)

### 5.3 Security lesson

Hiding a page by removing its link is **security through obscurity**. It is not access control: everything sent to the browser (HTML, JavaScript, routes) can be read by the user. The Score Board is meant to be easy to find, but the same mistake on a real admin page lets any attacker reach it. Sensitive pages must be protected **on the server side** by authentication and authorization checks, not just hidden in the interface.

From now on, the Score Board is the starting point for the next labs. It lists all challenges, grouped by category (Injection, XSS, Broken Access Control, and others), with their difficulty and progress.

---

## Summary

| Task | Result |
|---|---|
| Install Juice Shop via Docker | `docker pull bkimminich/juice-shop`, then `docker run --rm -p 3000:3000 bkimminich/juice-shop`. Juice Shop 20.5.0 is served on http://localhost:3000 |
| Register a new account | `mohamed.benalia@juice-sh.op`: "Registration completed successfully" |
| Log in as the new user | Logged in; the account menu shows the user's email |
| Explore the application | Products, product details and reviews, search, basket, side menu, About Us, account menu |
| Find the hidden page | **`http://localhost:3000/#/score-board`**, found by reading the client-side routes in `main.js`. The *Score Board* challenge is solved (1/192) |
