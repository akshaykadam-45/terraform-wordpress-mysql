# Infrastructure Architecture Diagrams

## High-Level Architecture

```
                                    ┌─────────────┐
                                    │   Internet  │
                                    └──────┬──────┘
                                           │
                                    ┌──────▼──────┐
                                    │   Route 53  │
                                    │    (DNS)    │
                                    └──────┬──────┘
                                           │
                               ┌───────────▼───────────┐
                               │  Application Load     │
                               │     Balancer          │
                               │  (Port 80/443)        │
                               └───────┬───────────────┘
                                       │
                       ┌───────────────┼───────────────┐
                       │               │               │
                ┌──────▼──────┐ ┌─────▼──────┐ ┌─────▼──────┐
                │  WordPress  │ │ WordPress  │ │ WordPress  │
                │  Instance 1 │ │ Instance 2 │ │ Instance N │
                │   (AZ-1)    │ │   (AZ-2)   │ │   (AZ-N)   │
                └──────┬──────┘ └─────┬──────┘ └─────┬──────┘
                       │              │              │
                       └──────────────┼──────────────┘
                                      │
                               ┌──────▼──────┐
                               │    MySQL    │
                               │   Database  │
                               │  (Private)  │
                               └─────────────┘
```

## Network Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     VPC: 10.0.0.0/16                             │
│                                                                   │
│  ┌────────────────────────────────────────────────────────────┐ │
│  │                    Internet Gateway                         │ │
│  └────────────────────────────┬───────────────────────────────┘ │
│                                │                                 │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │              Public Route Table                          │   │
│  │              Destination: 0.0.0.0/0 → IGW              │   │
│  └──────────────────┬──────────────────┬──────────────────┘   │
│                     │                  │                        │
│  ┌──────────────────▼────────┐  ┌─────▼──────────────────┐   │
│  │   Public Subnet 1         │  │  Public Subnet 2        │   │
│  │   10.0.1.0/24             │  │  10.0.2.0/24            │   │
│  │   Availability Zone A     │  │  Availability Zone B    │   │
│  │                           │  │                         │   │
│  │  ┌──────────────────┐    │  │  ┌──────────────────┐  │   │
│  │  │ WordPress EC2    │    │  │  │ WordPress EC2    │  │   │
│  │  │ - Public IP      │    │  │  │ - Public IP      │  │   │
│  │  │ - Apache/PHP     │    │  │  │ - Apache/PHP     │  │   │
│  │  └──────────────────┘    │  │  └──────────────────┘  │   │
│  │                           │  │                         │   │
│  │  ┌──────────────────┐    │  │  ┌──────────────────┐  │   │
│  │  │  NAT Gateway     │    │  │  │  NAT Gateway     │  │   │
│  │  │  + Elastic IP    │    │  │  │  + Elastic IP    │  │   │
│  │  └────────┬─────────┘    │  │  └────────┬─────────┘  │   │
│  └───────────┼───────────────┘  └───────────┼────────────┘   │
│              │                               │                 │
│  ┌───────────▼────────────────────────────────▼───────────┐   │
│  │          Private Route Tables                           │   │
│  │          RT1: 0.0.0.0/0 → NAT-GW-1                     │   │
│  │          RT2: 0.0.0.0/0 → NAT-GW-2                     │   │
│  └──────────────────┬──────────────────┬──────────────────┘   │
│                     │                  │                        │
│  ┌──────────────────▼────────┐  ┌─────▼──────────────────┐   │
│  │   Private Subnet 1        │  │  Private Subnet 2       │   │
│  │   10.0.11.0/24            │  │  10.0.12.0/24           │   │
│  │   Availability Zone A     │  │  Availability Zone B    │   │
│  │                           │  │                         │   │
│  │  ┌──────────────────┐    │  │                         │   │
│  │  │  MySQL EC2       │    │  │  (Reserved for HA)      │   │
│  │  │  - No Public IP  │    │  │                         │   │
│  │  │  - Port 3306     │    │  │                         │   │
│  │  └──────────────────┘    │  │                         │   │
│  └───────────────────────────┘  └─────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Security Group Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Internet                                 │
│                            ▲                                     │
│                            │ HTTP (80) / HTTPS (443)             │
│                            │ Source: 0.0.0.0/0                   │
└────────────────────────────┼─────────────────────────────────────┘
                             │
                   ┌─────────▼──────────┐
                   │  ALB Security Group │
                   │                     │
                   │  Inbound:           │
                   │  - Port 80 (HTTP)   │
                   │  - Port 443 (HTTPS) │
                   │                     │
                   │  Outbound:          │
                   │  - All traffic      │
                   └─────────┬───────────┘
                             │ HTTP (80)
                             │ Source: ALB-SG
                             │
              ┌──────────────▼──────────────┐
              │ WordPress Security Group    │
              │                             │
              │  Inbound:                   │
              │  - Port 80 from ALB-SG      │
              │  - Port 22 from 0.0.0.0/0  │
              │    (SSH for management)     │
              │                             │
              │  Outbound:                  │
              │  - All traffic              │
              └──────────────┬──────────────┘
                             │ MySQL (3306)
                             │ Source: WordPress-SG
                             │
                   ┌─────────▼───────────┐
                   │  MySQL Security Group│
                   │                      │
                   │  Inbound:            │
                   │  - Port 3306 from    │
                   │    WordPress-SG      │
                   │  - Port 22 from      │
                   │    VPC CIDR          │
                   │                      │
                   │  Outbound:           │
                   │  - All traffic       │
                   └──────────────────────┘
```

## Traffic Flow Diagram

```
1. User Request
   │
   ├─→ Internet → Route 53 (DNS)
   │
2. Load Balancing
   │
   ├─→ ALB (Health Check: /health.html)
   │   │
   │   ├─→ Target Group
   │   │   │
   │   │   ├─→ WordPress Instance 1 (AZ-1) ─┐
   │   │   │                                  │
   │   │   └─→ WordPress Instance 2 (AZ-2) ─┤
   │                                         │
3. Application Processing                    │
   │                                         │
   └─→ WordPress (Apache/PHP) ◄──────────────┘
       │
       ├─→ Read/Write Operations
       │
4. Database Query
   │
   └─→ MySQL Database (Private Subnet)
       │
       ├─→ Query Processing
       │
       └─→ Response

Response Flow (Reverse Path):
MySQL → WordPress → ALB → User
```

## Deployment Flow

```
┌─────────────────────────────────────────────────────────────┐
│  Step 1: Network Infrastructure                             │
│  ────────────────────────────────────────────────────────  │
│  1. Create VPC                                              │
│  2. Create Internet Gateway                                 │
│  3. Create Public Subnets (2)                              │
│  4. Create Private Subnets (2)                             │
│  5. Create NAT Gateways (2) with Elastic IPs               │
│  6. Create Route Tables                                     │
│  7. Associate Route Tables with Subnets                    │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│  Step 2: Security Configuration                             │
│  ────────────────────────────────────────────────────────  │
│  1. Create ALB Security Group                               │
│  2. Create WordPress Security Group                         │
│  3. Create MySQL Security Group                             │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│  Step 3: Compute Resources                                  │
│  ────────────────────────────────────────────────────────  │
│  1. Launch MySQL EC2 Instance (Private Subnet)             │
│     - Install MySQL                                         │
│     - Configure database                                    │
│     - Create WordPress database and user                   │
│  2. Launch WordPress EC2 Instances (Public Subnets)        │
│     - Install Apache, PHP                                   │
│     - Download WordPress                                    │
│     - Configure WordPress                                   │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│  Step 4: Load Balancer Configuration                        │
│  ────────────────────────────────────────────────────────  │
│  1. Create Application Load Balancer                        │
│  2. Create Target Group                                     │
│  3. Register WordPress Instances                            │
│  4. Configure Health Checks                                 │
│  5. Create HTTP Listener                                    │
└─────────────────┬───────────────────────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────────────────────┐
│  Step 5: Verification                                       │
│  ────────────────────────────────────────────────────────  │
│  1. Check Target Health                                     │
│  2. Verify WordPress Accessibility                          │
│  3. Test Database Connectivity                             │
│  4. Validate Load Balancing                                │
└─────────────────────────────────────────────────────────────┘
```

## Component Dependency Graph

```
                    ┌──────────┐
                    │   VPC    │
                    └────┬─────┘
                         │
         ┌───────────────┼───────────────┐
         │               │               │
    ┌────▼─────┐   ┌────▼─────┐   ┌────▼─────┐
    │ Internet │   │  Public  │   │ Private  │
    │ Gateway  │   │ Subnets  │   │ Subnets  │
    └────┬─────┘   └────┬─────┘   └────┬─────┘
         │              │              │
         │         ┌────▼────┐    ┌────▼────┐
         │         │   NAT   │    │         │
         │         │ Gateway │    │         │
         │         └─────────┘    │         │
         │                        │         │
    ┌────▼─────────────────┐     │         │
    │  Security Groups     │     │         │
    │  - ALB-SG           │     │         │
    │  - WordPress-SG      │     │         │
    │  - MySQL-SG          │     │         │
    └────┬─────────────────┘     │         │
         │                        │         │
    ┌────▼────────┐         ┌────▼────┐   │
    │     ALB     │         │WordPress│   │
    │             │◄────────┤Instances│   │
    └─────────────┘         └────┬────┘   │
                                 │         │
                            ┌────▼─────────▼──┐
                            │     MySQL        │
                            │    Instance      │
                            └──────────────────┘
```

## Resource Count Summary

| Resource Type              | Count | Purpose                        |
|---------------------------|-------|--------------------------------|
| VPC                       | 1     | Network isolation              |
| Internet Gateway          | 1     | Internet access                |
| NAT Gateway               | 2     | Private subnet internet access |
| Elastic IP                | 2     | NAT Gateway addresses          |
| Public Subnet             | 2     | WordPress hosting              |
| Private Subnet            | 2     | Database hosting               |
| Route Table               | 3     | Traffic routing                |
| Security Group            | 3     | Firewall rules                 |
| EC2 Instance (WordPress)  | 2+    | Web application                |
| EC2 Instance (MySQL)      | 1     | Database server                |
| Application Load Balancer | 1     | Traffic distribution           |
| Target Group              | 1     | Instance registration          |
| Listener                  | 1     | Request handling               |
| **Total**                 | **20+** | **Minimum resources**        |
