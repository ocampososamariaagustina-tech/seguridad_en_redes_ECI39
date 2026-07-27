# Password Cracking Lab: Understanding Password Strength with Hashcat

**Level:** Introductory
**Duration:** ~45–60 minutes
**Prerequisites:** None (command line basics helpful but not required)

## ⚠️ Ethics & Scope Notice

This exercise is for **educational purposes only**, to help you understand *why* password choices matter and *how* attackers exploit weak ones. You will only crack hashes that:

1. You generate yourself in this exercise, or
2. Are provided by your instructor as known "practice" hashes.

**Never** use hashcat against systems, accounts, or password hashes you do not own or do not have explicit written authorization to test. Doing so is illegal in most jurisdictions (e.g., unauthorized access laws) and a serious ethics violation. Password cracking skills are used legitimately by security professionals during authorized penetration tests and password audits — always within that authorized scope.

---

## Learning Objectives

By the end of this lab, you will be able to:
- Explain the difference between hashing and encryption
- Generate password hashes (MD5, SHA-256)
- Use hashcat to perform a **dictionary attack** and a **brute-force attack**
- Explain why hash speed, password length, and complexity affect crack time
- Articulate practical takeaways for choosing strong passwords

---

## Part 1: Setup

### On Windows

1. Download hashcat from the official site: https://hashcat.net/hashcat/
2. Extract the ZIP file to a folder, e.g. `C:\hashcat`
3. Open **PowerShell** or **Command Prompt**, navigate to that folder:
   ```
   cd C:\hashcat
   ```
4. Verify it runs:
   ```
   .\hashcat.exe -b
   ```
   This runs a benchmark and confirms hashcat detects your CPU/GPU.

### On macOS

1. Install [Homebrew](https://brew.sh/) if you don't already have it.
2. Install hashcat:
   ```
   brew install hashcat
   ```
3. Verify it runs:
   ```
   hashcat -b
   ```

> **Note:** Apple Silicon (M1/M2/M3) Macs run hashcat on CPU only in most Homebrew builds — that's fine for this exercise since we're using small wordlists and short passwords.

---

## Part 2: Generate Your Own Hashes

We'll create a small file of "practice" passwords and hash them ourselves, so nothing here touches a real account.

1. Create a file called `practice_passwords.txt` with the following content (one password per line):
   ```
   sunshine
   dragon22
   Tr0ub4dor
   letmein
   Passw0rd!
   ```

2. Generate MD5 hashes of each line. On **macOS/Linux**:
   ```
   while read pw; do echo -n "$pw" | md5 -q; done < practice_passwords.txt > practice_hashes.txt
   ```
   On **Windows (PowerShell)**:
   ```powershell
   Get-Content practice_passwords.txt | ForEach-Object {
       [BitConverter]::ToString([System.Security.Cryptography.MD5]::Create().ComputeHash([System.Text.Encoding]::UTF8.GetBytes($_))) -replace '-',''
   } | Set-Content practice_hashes.txt
   ```

3. Open `practice_hashes.txt` and confirm you have 5 lines of 32-character hex strings. These are your **hash values** — this is what a compromised database (e.g., of user credentials) typically looks like: no plaintext, just hashes.

---

## Part 3: Get a Wordlist

We'll use the well-known **rockyou.txt** wordlist (a list of ~14 million real passwords leaked in a 2009 breach, commonly used in security education).

- Download a trimmed version for this lab (~10,000 lines) from your instructor, or:
- On **macOS**:
  ```
  curl -L -o rockyou.txt https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords/Leaked-Databases/rockyou-75.txt
  ```
- On **Windows (PowerShell)**:
  ```powershell
  Invoke-WebRequest -Uri "https://raw.githubusercontent.com/danielmiessler/SecLists/master/Passwords/Leaked-Databases/rockyou-75.txt" -OutFile rockyou.txt
  ```

> Full rockyou.txt is ~130MB; the trimmed version is enough to crack our weak sample passwords in seconds.

---

## Part 4: Dictionary Attack

Hashcat identifies hash types by "mode" numbers. MD5 is mode `0`.

Run:
```
hashcat -m 0 -a 0 practice_hashes.txt rockyou.txt
```

- `-m 0` → hash type is MD5
- `-a 0` → attack mode is "straight" (dictionary attack)
- `practice_hashes.txt` → the hashes to crack
- `rockyou.txt` → the wordlist to try

**Expected result:** `sunshine`, `dragon22`, and `letmein` should crack almost instantly — they're common enough to appear in the wordlist. `Tr0ub4dor` and `Passw0rd!` likely will **not** crack with the dictionary alone, because leetspeak substitutions and capitalization aren't in the plain wordlist.

To see already-cracked results again:
```
hashcat -m 0 practice_hashes.txt --show
```

---

## Part 5: Rule-Based Attack (Leetspeak & Capitalization)

Hashcat supports **rules** that mutate wordlist entries (e.g., `password` → `P@ssw0rd`). Try the built-in `best64` ruleset:

```
hashcat -m 0 -a 0 practice_hashes.txt rockyou.txt -r rules/best64.rule
```

This applies common mutations (capitalize first letter, append numbers, substitute letters for symbols) to every word in the list. Check if `Passw0rd!` or `Tr0ub4dor` cracks now.

---

## Part 6: Brute-Force Attack (Mask Attack)

For passwords not in any wordlist, attackers fall back to trying every possible combination. This is exponentially slower, so we'll test it only on a short, simple password.

1. Create a new hash of just the word `abc123`:
   - macOS: `echo -n "abc123" | md5 -q > short_hash.txt`
   - Windows: adapt the PowerShell snippet from Part 2 with the single password.

2. Run a mask attack assuming a 6-character lowercase+digit password:
   ```
   hashcat -m 0 -a 3 short_hash.txt ?l?l?l?d?d?d
   ```
   - `-a 3` → brute-force / mask attack
   - `?l` → lowercase letter, `?d` → digit
   - This tries every combination of 3 letters + 3 digits

3. Time it, then try increasing to a 8-character mask (`?l?l?l?l?l?d?d?d`) and note how much longer it takes.

---

## Part 7: Discussion Questions

Answer these in a short write-up (½–1 page):

1. Which practice passwords cracked fastest, and why?
2. Why did adding rules (Part 5) crack passwords a plain dictionary attack (Part 4) couldn't?
3. Roughly how did crack time change between the 6-character and 8-character mask attack in Part 6? What does this tell you about the value of password *length*?
4. Given what you observed, what are 3 concrete recommendations you'd give a friend for choosing a password?
5. Why is salting (adding random data before hashing) a defense that this whole exercise doesn't account for? (Look this up if unfamiliar.)

---

## Instructor Notes (Optional Extension)

- Repeat Part 2–4 using **SHA-256** (`-m 1400`) and **bcrypt** (`-m 3200`) hashes of the same passwords, and compare crack speed. This nicely demonstrates why bcrypt/Argon2 are preferred for password storage — they're deliberately slow, unlike MD5/SHA which are built for speed.
- For a classroom benchmark comparison, run `hashcat -b -m 0` vs `hashcat -b -m 3200` and compare hashes/second — the difference is often 4–6 orders of magnitude.
