# 🔗 Shortlink API (Rails + Turbo)

A simple URL shortener built with **Ruby on Rails 8**, using **Turbo Stream** for dynamic UI updates (no page reload).
[Video demo](https://youtu.be/JI3fpDG8HiU)
---

## 🚀 Features

- Encode long URLs into short links
- Decode short links back to original URLs
- Real-time UI updates using Turbo Stream
- Error handling (invalid URL, not found)
- Clean, minimal UI with TailwindCSS

---

## 🛠 Tech Stack

- Ruby on Rails 8
- Turbo (Hotwire)
- TailwindCSS
- SQLite (default)

---

## 📦 Setup

```bash
$ git clone <your-repo>
$ cd shortlink
$ bundle install
$ bin/rails db:create db:migrate
$ bin/dev
```
Open http://localhost:3000

## API Endpoints

1. Encode
```
curl --location 'http://localhost:3000/encode' \
--header 'Content-Type: application/json' \
--data '{
  "short_link": {
    "original_url": "https://example.com"
  }
}'

### Response

{
  "status": "success",
  "data": {
    "short_code": "abc123",
    "original_url": "https://example.com"
  }
}
```


2. Decode

```
curl --location 'http://localhost:3000/decode?short_code=abc123'

### Response
{
  "status": "success",
  "data": {
    "original_url": "https://example.com"
  }
}
```

### Potential issue
# ⚠️ Potential Issues & Risks

## 1. Short Code Collisions
- Randomly generated codes may collide under high traffic

**Mitigation**
- Retry generation with limit

---

## 2. Predictable Short Codes (Security Risk)
- Sequential or weak random codes can be guessed

**Mitigation**
- Use strong randomness (`SecureRandom`)
- Increase code length

---

## 3. Open Redirect Abuse
- Can be used for phishing / spam links

**Mitigation**
- Validate URL scheme (`http`, `https`)
- Add domain blacklist / whitelist
- Should add a verified step to show the real redirection before they are redirected

---

## 4. Missing Rate Limiting
- Vulnerable to brute force or spam requests

**Mitigation**
- Use Rack::Attack or API gateway throttling

---

## 5. No Authentication / Authorization
- Anyone can create unlimited short links

**Mitigation**
- Add API key or user authentication if needed

---

## 6. Performance Bottleneck (Read-heavy)
- Decode endpoint can become a hotspot

**Mitigation**
- Add caching (Redis)
- Use CDN or edge caching

---
