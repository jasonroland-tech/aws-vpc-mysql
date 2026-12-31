# Lakeview Network and Database: VPC, Linux Server and MySQL

> **Loom walkthrough:** _link coming soon_ · **Status:** built and tested

**AWS Lab 5 of the Lakeview Health cloud engineering series.**

Lakeview Health keeps records in spreadsheets on shared computers. It needs a network of its own, a server it can manage safely, and a real database. This lab builds a VPC with public and private subnets, manages a Linux server over SSH, and runs MySQL on EC2.

## What this proves

| Skill | Evidence |
| --- | --- |
| AWS networking | VPC with public and private subnets, route tables, internet gateway, NAT gateway and S3 endpoint ([screenshot 01](screenshots/01-vpc-resource-map.png)) |
| Network security | Security group rules limited to one address |
| Secure server access | SSH with a locked down key file ([screenshot 04](screenshots/04-ssh-login.png)) |
| Linux administration | Files, permissions, archives and scripts ([screenshot 06](screenshots/06-permissions.png)) |
| Database setup | MySQL installed and running on Ubuntu ([screenshot 10](screenshots/10-mysql-active.png)) |
| SQL | Tables created, rows added, changed and deleted ([`sql/`](sql)) |
| Troubleshooting | Real SSH, permission and SQL errors, listed under What I learned |

## Design

```
project-vpc
├── Public subnet  ──▶ internet gateway ──▶ internet
│     └── Ubuntu server (SSH from one address)
└── Private subnet ──▶ NAT gateway ──▶ internet, outbound only
      │                └── S3 endpoint ──▶ S3 without the internet
      └── empty in this lab

Default VPC
└── database-server: Ubuntu + MySQL, used from the server itself
```

The network lab and the database lab were **two separate builds**. The database ran in the default VPC. In production it belongs in the private subnet above.

## Decisions and trade-offs

| Chose | Instead of | Why | Production would |
| --- | --- | --- | --- |
| MySQL on its own EC2 server | Amazon RDS | Installing it teaches what RDS does for you | Use RDS for backups, patching and failover |
| Database in the default VPC | The private subnet | Quick to reach for a first database lab | Private subnet, with port 3306 open only to the app servers |
| One Availability Zone | Two | Lower cost for a lab | Use at least two, so one zone can fail |
| NAT gateway for the private subnet | No outbound access | Private servers still need updates | Do the same, with one NAT gateway per zone |
| Order table that stores plain ids | Primary and foreign keys | Matches the lab | Add keys, so an order can't point to a customer who doesn't exist |
| Rules for ports 25, 80 and 443 too | SSH only | The lab asked for them | Open only the ports that are in use |

## Results

| Test | Expected | Result |
| --- | --- | --- |
| Create the VPC | Subnets, routes and gateways connected | ✅ 2 subnets, 3 route tables, 3 network connections (01) |
| Launch a server in the public subnet | Running with a public IP | ✅ `t3.micro` running in `project-vpc` (03) |
| Sign in with SSH | Ubuntu prompt | ✅ Signed in with the key file (04) |
| Make one file runnable and one read only | `rwxrwxr-x` and `r--r--r--` | ✅ Both confirmed with `ls -l` (06) |
| Run a script that was blocked | Script runs after the fix | ✅ `Permission denied`, then it ran after `chmod +x` (07) |
| Archive and compress a folder | Smaller file | ✅ 10K down to 225 bytes (08) |
| Install MySQL | `active (running)` | ✅ Running and set to start at boot (10) |
| Create a database and table | Listed with the right columns | ✅ `one_percent` and `coffee_table` (11, 12) |
| Delete and update single rows | 1 row affected each time | ✅ 1 row each (13) |
| Query all three tables | 6, 5 and 4 rows | ✅ 6, 5 and 4 rows (15) |

**Not captured:** the corrected security group rules, the route entries inside each route table, and the teardown.

The VPC and servers were built in the console, so this repo has no Terraform for them. For the same kind of network in code, see [aws-app-platform](https://github.com/jasonroland-tech/aws-app-platform).

## Screenshots

Redacted: account ID, resource IDs, IPs and host names. The script in 07 ran on a Linode practice server.

| # | Shows |
| --- | --- |
| 01 | VPC resource map |
| 02 | Security group, first try (wrong VPC and wrong source address) |
| 03 | Ubuntu server in the public subnet |
| 04 | SSH sign in |
| 05 | Project folders and files |
| 06 | Permissions before and after |
| 07 | Permission denied, then fixed |
| 08 | Archive and compressed file |
| 09 | Database server running |
| 10 | MySQL active |
| 11, 12 | Database and first table created |
| 13 | Rows deleted and updated |
| 14 | Rows added, and an error from a wrong table name |
| 15 | All three tables |

## What I learned

- **A security group belongs to one VPC.** I made the first one in the wrong VPC. A server in `project-vpc` can't use it.
- **SSH needs your public address.** The connection timed out because the rule had the wrong source address. I looked up my public IP, used it with `/32`, and it connected. A timeout usually means a network rule, not a bad key.
- **The key file must be private.** `chmod 400` makes it readable only by you. SSH refuses a key that others can read.
- **`Permission denied` on a script means it isn't runnable yet.** `ls -l` showed no `x`. `chmod +x` fixed it.
- **Read the SQL error first.** `ERROR 1146 ... customer_table doesn't exist` told me exactly what was wrong. The table was `customer_name`.
- **`WHERE` protects the other rows.** Without it, `UPDATE` and `DELETE` change the whole table.

## Explain it three ways

- **To engineers:** A single AZ VPC with a public and a private subnet, an internet gateway, a NAT gateway and an S3 gateway endpoint. A separate Ubuntu instance runs MySQL with three related tables.
- **To managers:** Public facing parts and private data get separate areas, so a mistake in one doesn't expose the other. Records live in one database instead of many files.
- **To executives:** This is the base for keeping patient data off the public internet. It lowers the chance of a breach and gives staff one place to find correct records.

## Engineering standards

- **Every push:** the SQL files run against a real MySQL server and the row counts are checked, and a Trivy scan for misconfigurations and committed secrets, published to the repo's Security tab.
- **Changes go through pull requests** with a template (what and why, testing, risk and rollback, security impact) and a CODEOWNERS file.

## Run it

See [LAB-GUIDE.md](LAB-GUIDE.md). Built on [aws-landing-zone](https://github.com/jasonroland-tech/aws-landing-zone).

---

## Lakeview Health cloud engineering series

| # | Project | Focus |
| --- | --- | --- |
| 1 | [aws-landing-zone](https://github.com/jasonroland-tech/aws-landing-zone) | Organizations, SCPs, org CloudTrail, Okta sign in |
| 2 | [aws-app-platform](https://github.com/jasonroland-tech/aws-app-platform) | VPC, ECS Fargate, ALB with WAF, Multi AZ RDS |
| 3 | [aws-terraform-ansible](https://github.com/jasonroland-tech/aws-terraform-ansible) | Terraform modules, EC2, S3, Ansible, nginx |
| 4 | [aws-container-cicd](https://github.com/jasonroland-tech/aws-container-cicd) | Docker, Jenkins pipeline, Kubernetes manifests |
| 5 | **aws-vpc-mysql** (this repo) | VPC, public and private subnets, Linux, MySQL |
| 6 | [aws-iam-access](https://github.com/jasonroland-tech/aws-iam-access) | IAM users, groups, roles, custom policy, MFA |

Identity and access management labs: see the [identity lab series](https://github.com/jasonroland-tech/active-directory-lab#lakeview-health-identity-lab-series).
