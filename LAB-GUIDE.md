# Lab guide: a VPC, a Linux server and MySQL

**Scenario:** Lakeview Health keeps records in spreadsheets on shared computers. It needs its own network, a server it can manage safely, and a real database.

**Three parts, about 30, 45 and 45 minutes.**
**Cost while running: about 7 cents an hour** in Parts 1 and 2, mostly the NAT gateway, and **about 2 cents an hour** in Part 3. Delete the NAT gateway as soon as you finish Part 2.

📸 = screenshot for the README. Redact account IDs, resource IDs and IPs.

## Before you start

- [ ] An AWS sign in that can manage VPC and EC2.
- [ ] A terminal.
- [ ] Clone this repo into your labs folder.

## Part 1: The network (30 min)

**1. Create the VPC.** VPC console > **Create VPC** > **VPC and more**:
- Name: `project`. IPv4 CIDR: `10.0.0.0/16`
- Availability Zones: 1. Public subnets: 1. Private subnets: 1
- NAT gateway: 1. VPC endpoints: S3 Gateway
- DNS hostnames and DNS resolution: on

Open the **Resource map**. 📸

| Piece | Why |
| --- | --- |
| Public subnet | Has a route to the internet gateway |
| Private subnet | No way in from the internet |
| NAT gateway | Lets private servers download updates, one way only |
| S3 endpoint | Reaches S3 without the internet, for free |

**2. Find your public IP.**
```bash
curl -4 https://checkip.amazonaws.com
```

**3. Create the security group.** **Security groups** > **Create**. Name it `week2-day2-sg` and **choose `project-vpc`**. Add SSH (22) from your IP with `/32`.

*Why:* A security group works only in its own VPC. `/32` means exactly one address. The lab also added ports 25, 80 and 443. Nothing uses them, so you can leave them out.

## Part 2: The Linux server (45 min)

**4. Launch it.** EC2 console > **Launch instances**:
- AMI: Ubuntu. Size: `t3.micro`
- Key pair: create `week2-key` as `.pem`
- Network: `project-vpc`, the public subnet, auto assign public IP on
- Security group: `week2-day2-sg`

📸 the instance summary.

**5. Sign in.**
```bash
cd ~/Downloads
chmod 400 week2-key.pem
ssh -i week2-key.pem ubuntu@SERVER_PUBLIC_IP
```
📸

*Why:* If this times out, check the source address in the security group first.

**6. Make folders and files.**
```bash
mkdir project
mkdir project/src
mkdir project/docs
touch project/src/main.py
touch project/docs/README.md
sudo apt install tree -y
tree project
```
Expect `3 directories, 2 files`. 📸

**7. Change permissions.**
```bash
chmod +x project/src/main.py
chmod 444 project/docs/README.md
ls -l project/src project/docs
```
Expect `-rwxrwxr-x` and `-r--r--r--`. 📸

*Why:* `x` means it can run. `444` means everyone can read it and nobody can change it.

**8. Write a script and run it.**
```bash
echo 'echo "Hello from Lakeview"' > hello.sh
./hello.sh
chmod +x hello.sh
./hello.sh
```
The first run fails with `Permission denied`. The second works. 📸

**9. Archive and compress.**
```bash
tar -cf project.tar project
gzip -k project.tar
ls -lh
```
📸 Expect `project.tar.gz` to be much smaller.

*Why:* `tar` makes one file out of many. `gzip` makes it smaller. `-k` keeps the original.

**10. Clean up.** In this order:
- Terminate the server.
- Delete the NAT gateway and wait until it says **Deleted**.
- Release the Elastic IP.
- Delete the VPC.

*Why:* The NAT gateway and Elastic IP cost money even when nothing uses them.

## Part 3: The database (45 min)

**11. Launch `database-server`.** Ubuntu, `t3.micro`. SSH from your IP only. **Do not open port 3306.** 📸

*Why:* You use MySQL from the server itself, so the database needs no open port.

**12. Install MySQL.** Sign in, then:
```bash
sudo apt update
sudo apt install mysql-server -y
sudo systemctl status mysql
```
Expect `active (running)`. Press `q` to leave. 📸

**13. Open MySQL.**
```bash
sudo mysql
```

**14. Build the database.** Type or paste the lines from [`sql/01-schema.sql`](sql/01-schema.sql), then check:
```sql
SHOW DATABASES;
DESCRIBE coffee_table;
```
📸

*Why:* A database is the filing cabinet. A table is one drawer. Every SQL line ends with `;`. If you see `->`, MySQL is waiting for it.

**15. Add and change rows** with [`sql/02-data.sql`](sql/02-data.sql).

*Why:* `UPDATE` with `WHERE id = 5` changes one row. Without `WHERE` it changes them all.

**16. Check the result** with [`sql/03-check.sql`](sql/03-check.sql). Expect 6, 5 and 4 rows. 📸

**17. Clean up.** Type `exit`, then terminate `database-server`. 📸 **Terminated**.
