# Mail protocols
**Simple Mail Transfer Protocol (SMTP)** is an application-layer protocol primarily responsible for sending and relaying email messages across the Internet. SMTP functions as the standard protocol for transferring email messages from email clients to email servers or between mail servers. When a user composes an email, their email client (such as Microsoft Outlook or Thunderbird) connects to an SMTP server, usually on **port 25** (standard SMTP), **587** (submission port typically used with STARTTLS encryption), or **465** (implicit TLS encryption). The client initiates the communication with commands like `EHLO` (extended hello), identifies itself, specifies the sender’s address using `MAIL FROM`, and the recipient's address with `RCPT TO`. After negotiating and agreeing upon the recipient and sender details, the client uses the `DATA` command to transmit the actual email content, including headers, body, and attachments. SMTP servers then use DNS MX records to determine how and where to forward the email message, eventually reaching the recipient's SMTP server, which accepts and stores the message for retrieval by the recipient. SMTP is specifically designed to handle the delivery and forwarding of email messages but does not manage storage or retrieval.

On the other hand, SMTP alone does not inherently ensure security, confidentiality, or authentication. To address security concerns, SMTP is typically combined with security extensions such as STARTTLS, which encrypts the SMTP session after it has started, or SSL/TLS from the beginning, protecting data during transit. Additional authentication mechanisms, like SMTP Authentication (SMTP AUTH), prevent unauthorized email relay and help to mitigate spam and spoofing attacks.

**Internet Message Access Protocol (IMAP)** is an application-layer protocol used primarily for accessing, managing, and synchronizing emails stored on a remote mail server. Unlike SMTP, which handles sending emails, IMAP enables users to access their email from multiple devices, providing consistent email management across these devices. Clients typically connect to IMAP servers on standard *port 143* or the secure port *993* when SSL/TLS encryption is enabled. After establishing a connection, the client authenticates itself to the IMAP server using login credentials (username/password). Once authenticated, IMAP clients can access and interact with the stored email messages directly on the server, fetching either the full messages or only specific parts like headers or attachments, as requested. IMAP provides extensive capabilities to organize email through folders, labels, and flags (such as marking emails as read/unread, starred, important, etc.). Changes made on one device are synchronized automatically across all other devices connected via IMAP, providing consistency across multiple devices such as laptops, desktops, and mobile devices.

Security-wise, IMAP can operate securely using SSL/TLS encryption, typically utilizing port 993 to ensure that communication between the client and server is encrypted and secure. Although IMAP excels at synchronization and message management, it does not handle sending outgoing emails. Instead, outgoing emails are handled separately through SMTP.

> **CAUTION**:
> You are forbidden to do following excercises within Brno University of Technology network or anywhere else in the production where someone else other then you is responsible and accountable for netadmin and sysadmin!!!

## Part 1: Establish your own mail server
Let's run your own mail server with SMTP, IMAP and other mail-related services enabled. We specifically skip SPF, DKIM and DMARC. If you own some DNS domain, you can run the email server publicly and get better understanding about its operation.

Tutorial is intendend for Docker Mailserver project of version 15.*.

1. Create `.env` file with the following [contents](./env.example).

2. Create `docker-compose.yml` file with following [contents](./docker-compose.yml).

3. Prepare folder structure for persistant data. 
```bash
mkdir -p ./docker-data/dms/mail-data/*
mkdir -p ./docker-data/dms/mail-state/*
mkdir -p ./docker-data/dms/mail-logs/*
mkdir -p ./docker-data/dms/config/*
```
By wiping its content, you can restart this task.
```bash
rm -rf ./docker-data/dms/mail-data/*
rm -rf ./docker-data/dms/mail-state/*
rm -rf ./docker-data/dms/mail-logs/*
rm -rf ./docker-data/dms/config/*
```

4. Start the mail server `docker compose up` and keep execution of container in the foreground to troubleshoot errors.

5. Add user email accounts and initialize them by executing [following commands](./seed.sh). 

6. Run some email UA (such as Thunderbird, eM, Outlook) and connect to the mail server using credentials created in the previous step.

![New mail account in Thunderbird](./setup_account.jpg)

7. Send email somewhere and see if it was delivered. Try to test it towards some real (for instance your faculty account) and also disposable email services (such as Mailinator and account `ibs-test`).

![Mailinator SMTP log](./mailinator.jpg)


8. Open Wireshark and observe SMTP and IMAP interactions. How is IMAP used during the sending of new email? 

## Part 2: Send mail via SMTP
Let's get familiar with essential SMTP commands. Use your existing mail server, connect to it via CLI and craft email message.

1. Open connection towards port 25
```
nc localhost 25
```

2. Provide SMTP server with introduction
```
EHLO mail.trump.eu
```

3. Craft message envelope and start inputing data, beware to input commands separately:
```
MAIL FROM:<melanie@trump.eu>
RCPT TO:<donald@trump.eu>
DATA
```

4. Prepare email with minimum number of headers and simple body:
```
From:<kamala@trump.eu>
To:<joe@trump.eu>
Subject: SMTP from CLI test
Date: Mon, 12 Mar 2018 18:04:25 +0200
CLI lives forever!
.
```

5. Repeat and spoof as many parameters as you can!
