# GCP GKE Terraform 프로젝트

## 📌 프로젝트 개요

모듈화된 구조로 GCP에 GKE(Google Kubernetes Engine) 클러스터를 배포하는 Terraform 솔루션입니다.

### 주요 특징
- **5개 재사용 모듈**: VPC, IAM, Firewall, GKE Cluster, NodePool
- **Private Nodes + Cloud NAT**: 보안을 위한 private 노드 구성
- **최소 권한 원칙**: IAM 최소 권한으로 서비스 계정 구성
- **Workload Identity**: Pod가 GCP 리소스에 안전하게 접근
- **GCS Backend**: Terraform State를 GCS에 안전하게 저장
- **Production-Ready**: HA, 모니터링, 로깅 포함

---

## 🏗️ 디렉토리 구조

```
gcp-gke-terraform/
├── bootstrap/              # GCS bucket 생성 (일회성)
│   ├── main.tf
│   ├── variables.tf
│   └── terraform.tfvars (생성 필요)
├── modules/               # 재사용 가능한 모듈
│   ├── vpc/              # VPC, 서브넷, Cloud NAT
│   ├── iam/              # Service Account 및 IAM
│   ├── firewall/         # 방화벽 규칙
│   ├── gke-cluster/      # GKE Control Plane
│   └── gke-nodepool/     # Worker Node Pool
└── environments/
    └── prod/             # Production 환경
        ├── main.tf
        ├── variables.tf
        ├── terraform.tfvars (생성 필요)
        ├── backend.tf (생성 필요)
        └── outputs.tf
```

---

## 🚀 배포 가이드

### 사전 준비

#### 1. 필수 도구 설치

**Terraform 설치**
```bash
# Mac
brew tap hashicorp/tap
brew install hashicorp/tap/terraform

# 버전 확인
terraform version  # 1.0 이상 권장
```

**gcloud CLI 설치**
```bash
# Mac (Homebrew 사용)
brew install --cask google-cloud-sdk

# 버전 확인
gcloud version
```

**설치 후 Shell 재시작**
```bash
# .zshrc 다시 로드
source ~/.zshrc

# 또는 터미널 재시작
```

---

#### 2. GCP 프로젝트 준비

**프로젝트 생성**
```bash
# 프로젝트 생성
gcloud projects create YOUR-PROJECT-ID --name="Your Project Name"

# 프로젝트 설정
gcloud config set project YOUR-PROJECT-ID
```

**Billing 계정 연결**
```bash
# Billing 계정 확인
gcloud billing accounts list

# 프로젝트에 Billing 연결
gcloud billing projects link YOUR-PROJECT-ID \
  --billing-account=BILLING_ACCOUNT_ID
```

**필수 API 활성화**
```bash
gcloud services enable \
  compute.googleapis.com \
  container.googleapis.com \
  cloudresourcemanager.googleapis.com \
  iam.googleapis.com
```

⏱️ API 활성화는 2-3분 소요됩니다.

---

#### 3. GCP 인증 설정

**두 가지 인증이 필요합니다:**

**1) gcloud CLI 인증** (사용자 인증)
```bash
gcloud auth login
```
→ 브라우저에서 Google 계정으로 로그인

**2) Terraform 인증** (Application Default Credentials)
```bash
gcloud auth application-default login
```
→ 다시 브라우저에서 로그인 (Terraform이 GCP API를 호출하기 위한 인증)

**인증 차이점:**
- `gcloud auth login`: gcloud 명령어를 사용하기 위한 사용자 인증
- `gcloud auth application-default login`: Terraform 같은 애플리케이션이 GCP API를 호출하기 위한 인증

**인증 확인**
```bash
# 현재 인증 정보 확인
gcloud auth list

# 프로젝트 확인
gcloud config get-value project
```

---

### 배포 단계

#### 1단계: Bootstrap - GCS Bucket 생성

Terraform State를 저장할 GCS bucket을 생성합니다.

```bash
cd bootstrap

# terraform.tfvars 파일 생성
cp terraform.tfvars.example terraform.tfvars

# 프로젝트 ID 입력
vi terraform.tfvars
# project_id = "your-actual-project-id"
# region     = "asia-northeast3"  # 또는 원하는 리전

# 초기화 및 배포
terraform init
terraform plan
terraform apply
```

**출력 예시**:
```
bucket_name = "gke-terraform-state-your-project-id"
```

⚠️ **이 버킷 이름을 메모해두세요!**

---

#### 2단계: Backend 설정

```bash
cd ../environments/prod

# backend.tf 파일 생성
cp backend.tf.example backend.tf

# 프로젝트 ID를 실제 값으로 변경
vi backend.tf
```

**backend.tf 내용:**
```hcl
terraform {
  backend "gcs" {
    bucket = "gke-terraform-state-YOUR-PROJECT-ID"  # 1단계에서 생성한 버킷 이름
    prefix = "terraform/state/prod"
  }
}
```

---

#### 3단계: 환경 변수 설정

```bash
# terraform.tfvars 파일 생성
cp terraform.tfvars.example terraform.tfvars

# 실제 값으로 변경
vi terraform.tfvars
```

**반드시 수정해야 할 항목**:

```hcl
# 1. 프로젝트 ID (필수)
project_id = "your-actual-project-id"

# 2. 리전 (필수)
region = "asia-northeast3"  # Seoul 또는 원하는 리전

# 3. 현재 공인 IP (필수)
# 현재 IP 확인: curl ifconfig.me
authorized_networks = [
  "YOUR.IP.ADDRESS.HERE/32"  # 본인의 IP로 변경
]

# 4. 디스크 설정 (Quota 고려)
disk_size_gb = 30              # 디스크 크기
disk_type    = "pd-standard"   # HDD (pd-balanced는 SSD)
```

**선택사항**:
- cluster_name, network_name 등은 기본값 사용 가능
- machine_type, initial_node_count 등 커스터마이징 가능

---

#### 4단계: GKE 클러스터 배포

```bash
# 초기화 (Backend 연결)
terraform init

# 배포 계획 확인
terraform plan

# 배포 실행
terraform apply
```

**소요 시간**: 약 10-15분

**배포 순서**:
1. IAM Service Account 생성 (1분)
2. VPC & 서브넷 생성 (2-3분)
3. Cloud Router & NAT 생성 (1-2분)
4. Firewall 규칙 생성 (1분)
5. GKE Cluster 생성 (8-10분) ⏰
6. Node Pool 생성 (3-5분)

---

#### 5단계: kubectl 설정

```bash
# GKE 클러스터 인증 설정
gcloud container clusters get-credentials gke-cluster \
  --region asia-northeast3 \
  --project YOUR_PROJECT_ID

# 노드 확인
kubectl get nodes

# 예상 출력
NAME                                       STATUS   ROLES    AGE   VERSION
gke-gke-cluster-primary-node-pool-xxxxx   Ready    <none>   5m    v1.31.x
```

---

## 🔍 아키텍처 상세

### 네트워크 구성

```
Region: asia-northeast3 (Seoul) 또는 선택한 리전
├── VPC: gke-vpc (10.100.0.0/16)
│   └── Subnet: gke-subnet-a (10.100.1.0/24)
│       ├── Secondary Range (Pods): 10.200.0.0/16
│       └── Secondary Range (Services): 10.210.0.0/16
├── Cloud Router
└── Cloud NAT (아웃바운드 인터넷 접근)
```

### GKE 클러스터 구성

- **모드**: Regional (고가용성)
- **버전**: Kubernetes 1.31
- **Control Plane**: Multi-AZ (Google 관리)
- **Workload Identity**: 활성화
- **Logging**: Cloud Logging (System + Workloads)
- **Monitoring**: Cloud Monitoring + Managed Prometheus

### Node Pool 구성

- **머신 타입**: e2-medium (2 vCPU, 4GB RAM)
- **디스크**: 30GB pd-standard (HDD)
- **노드 수**: 1개 (asia-northeast3-a zone)
- **Auto Scaling**: 활성화 (min=1, max=1)
- **Auto Repair**: 활성화
- **Auto Upgrade**: 활성화

---

## 🔐 보안 Best Practice

### ❌ Git에 절대 커밋 금지

- `terraform.tfstate` (모든 인프라 정보)
- `terraform.tfvars` (실제 설정값)
- `backend.tf` (프로젝트 ID)
- `*.json` (GCP 인증 키)
- `kubeconfig*` (클러스터 접근 정보)

### ✅ Git에 포함

- `*.tf` 파일 (backend.tf 제외)
- `modules/` 전체
- `.gitignore`
- `*.example` 파일

---

## 🐛 트러블슈팅

### 1. API 활성화 오류

```
Error: Error creating Network: googleapi: Error 403
```

**해결책**:
```bash
gcloud services enable compute.googleapis.com
gcloud services enable container.googleapis.com
```

---

### 2. 권한 부족 오류

```
Error: googleapi: Error 403: Insufficient Permission
```

**해결책**:
```bash
# 현재 인증 확인
gcloud auth list

# 재인증
gcloud auth application-default login
```

---

### 3. SSD Quota 부족 오류

```
Error: Insufficient regional quota: resource "SSD_TOTAL_GB"
```

**원인**: GKE 클러스터가 요구하는 SSD 용량이 프로젝트 Quota를 초과

**해결책**:

**옵션 1: 디스크 타입 변경** (가장 빠름)
```hcl
# terraform.tfvars
disk_type = "pd-standard"  # HDD 사용
disk_size_gb = 30          # 디스크 크기 줄이기
```

**옵션 2: Quota 증가 요청**
1. [GCP Console - Quotas](https://console.cloud.google.com/iam-admin/quotas) 접속
2. "SSD_TOTAL_GB" 검색
3. 리전 선택 (예: asia-northeast3)
4. 할당량 증가 요청 (예: 250GB → 500GB)
5. 승인까지 몇 시간 ~ 1일 소요

**옵션 3: 다른 리전 사용**
```hcl
# terraform.tfvars
region = "us-central1"  # 다른 리전 시도
```

---

### 4. kubectl 연결 오류

```
error: You must be logged in to the server (Unauthorized)
```

**해결책**:
```bash
# 인증 재설정
gcloud container clusters get-credentials gke-cluster \
  --region asia-northeast3 \
  --project YOUR_PROJECT_ID

# 인증 확인
kubectl cluster-info
```

---

### 5. Terraform State Lock 오류

```
Error: Error acquiring the state lock
```

**원인**: 이전 작업이 비정상 종료되어 Lock이 남음

**해결책**:
```bash
# GCS에서 lock 파일 확인
gsutil ls gs://gke-terraform-state-YOUR_PROJECT_ID/terraform/state/prod/

# lock 파일 삭제 (주의: 다른 사용자가 작업 중이 아닌지 확인)
gsutil rm gs://gke-terraform-state-YOUR_PROJECT_ID/terraform/state/prod/default.tflock
```

---

## 💰 예상 월간 비용

| 항목 | 수량 | 월간 예상 (USD) |
|------|------|-----------------|
| **GKE Control Plane** | 1 | **$0** (무료) |
| e2-medium VM | 1 | $25 |
| Persistent Disk (30GB HDD) | 1 | $1.20 |
| Cloud NAT | 1 | $45 |
| Network Egress | ~50GB | $6 |
| Cloud Logging | 기본 | $3 |
| **합계** | - | **약 $80/월** |

### 비용 절감 방법

1. **미사용 시 삭제**:
   ```bash
   terraform destroy
   ```

2. **Preemptible VMs 사용**: 최대 80% 절감 (프로덕션 비권장)

3. **로깅 레벨 조정**: System components만 로깅

---

## 🧹 리소스 삭제

### 1단계: GKE 인프라 삭제

```bash
cd environments/prod

# 삭제 계획 확인
terraform plan -destroy

# 삭제 실행 (10-15분 소요)
terraform destroy
```

**삭제 순서**:
1. Node Pool 삭제
2. GKE Cluster 삭제
3. Firewall 규칙 삭제
4. Cloud NAT 삭제
5. Cloud Router 삭제
6. 서브넷 삭제
7. VPC 삭제
8. Service Account 삭제

---

### 2단계: Backend (GCS Bucket) 삭제

⚠️ **주의**: State 파일이 완전히 손실됩니다!

```bash
cd ../../bootstrap

# Terraform으로 삭제
terraform destroy

# 또는 수동으로 삭제
gsutil rm -r gs://gke-terraform-state-YOUR_PROJECT_ID/
```

---

### 3단계: 프로젝트 삭제 (선택사항)

```bash
# 프로젝트 전체 삭제
gcloud projects delete YOUR_PROJECT_ID
```

⚠️ 30일 이내 복구 가능합니다.

---

## 📚 참고 자료

- [GKE Documentation](https://cloud.google.com/kubernetes-engine/docs)
- [Terraform Google Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [GKE Best Practices](https://cloud.google.com/kubernetes-engine/docs/best-practices)
- [Workload Identity Guide](https://cloud.google.com/kubernetes-engine/docs/how-to/workload-identity)

---

## 🎯 다음 단계

1. **Workload Identity 설정**: Pod가 GCP 리소스에 안전하게 접근
2. **Ingress 배포**: 애플리케이션 외부 노출
3. **Monitoring 대시보드**: Cloud Console에서 모니터링 설정
4. **CI/CD 파이프라인**: GitHub Actions 또는 Cloud Build 연동

---

**프로젝트**: GCP GKE Terraform Infrastructure
**Terraform**: 1.0+
**Google Provider**: 5.0+
**Kubernetes**: 1.31
**기본 리전**: asia-northeast3 (Seoul)
