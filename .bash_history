gcloud sql connect obatlansia-mysql --user=root --quiet
gcloud sql users set-password root   --host=%   --instance=obatlansia-mysql   --password=RootPass123secure
mysql -h 127.0.0.1 -u root -pRootPass123secure < auth_db.sql
mysql -h 127.0.0.1 -u root -pRootPass123secure < medication_db.sql
mysql -h 127.0.0.1 -u root -pRootPass123secure --port=9470 < auth_db.sql
mysql -h 127.0.0.1 -u root -pRootPass123secure --port=9470 < medication_db.sql
gcloud sql connect obatlansia-mysql --user=root --quiet
gcloud sql connect obatlansia-mysql --user=root --quiet
gcloud run deploy medication-service   --region=asia-southeast2   --project=methodical-mesh-489706-a8
git clone https://github.com/Ianone-8bit/praktcc.git
cd praktcc/medication-service
gcloud run deploy medication-service   --source=.   --region=asia-southeast2   --allow-unauthenticated
g123230227@cloudshell:~ (methodical-mesh-489706-a8)$ git clone https://github.com/Ianone-8bit/praktcc.git
cd praktcc/medication-service
gcloud run deploy medication-service   --source=.   --region=asia-southeast2   --allow-unauthenticated
Cloning into 'praktcc'...
remote: Enumerating objects: 21628, done.
remote: Counting objects: 100% (21628/21628), done.
remote: Compressing objects: 100% (13802/13802), done.
remote: Total 21628 (delta 7197), reused 21624 (delta 7196), pack-reused 0 (from 0)
Receiving objects: 100% (21628/21628), 34.16 MiB | 7.25 MiB/s, done.
Resolving deltas: 100% (7197/7197), done.
Building using Dockerfile and deploying container to Cloud Run service [medication-service] in project [methodical-mesh-489706-a8] region [asia-southeast2]
Building and deploying new service...                                                                                                                                                                              
Deployment failed                                                                                                                                                                                                  
ERROR: (gcloud.run.deploy) The user-provided container failed to start and listen on the port defined provided by the PORT=8080 environment variable within the allocated timeout. This can happen when the container port is misconfigured or if the timeout is too short. The health check timeout can be extended. Logs for this revision might contain more information.
Logs URL: https://console.cloud.google.com/logs/viewer?project=methodical-mesh-489706-a8&resource=cloud_run_revision/service_name/medication-service/revision_name/medication-service-00001-z8w&advancedFilter=resource.type%3D%22cloud_run_revision%22%0Aresource.labels.service_name%3D%22medication-service%22%0Aresource.labels.revision_name%3D%22medication-service-00001-z8w%22 
For more troubleshooting guidance, see https://cloud.google.com/run/docs/troubleshooting#container-failed-t
cat ~/praktcc/medication-service/.env
gcloud run services update medication-service   --region=asia-southeast2   --set-env-vars="DB_HOST=/cloudsql/methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql"   --set-env-vars="DB_USER=root"   --set-env-vars="DB_PASSWORD=RootPass123secure"   --set-env-vars="DB_NAME=medication_db"   --set-env-vars="DB_PORT=3306"   --set-env-vars="AUTH_SERVICE_URL=https://obatlansia-auth-service-25672599351.asia-southeast2.run.app"   --set-env-vars="JWT_SECRET=rahasia123"   --set-env-vars="GCP_PROJECT_ID=methodical-mesh-489706-a8"   --set-env-vars="CORS_ORIGIN=*"   --add-cloudsql-instances=methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=medication-service AND resource.labels.revision_name=medication-service-00002-5qz"   --limit=50   --format="value(textPayload)"
cat ~/praktcc/medication-service/Dockerfile
gcloud run services update medication-service   --region=asia-southeast2   --port=8002
cat ~/praktcc/medication-service/Dockerfile
cat > ~/praktcc/medication-service/Dockerfile << 'EOF'
FROM python:3.11-slim AS builder
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    default-libmysqlclient-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

FROM python:3.11-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends \
    default-libmysqlclient-dev \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages
COPY --from=builder /usr/local/bin /usr/local/bin
COPY app/ ./app/
ENV PORT=8002
ENV PYTHONUNBUFFERED=1
EXPOSE 8002
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8002", "--workers", "2"]
EOF

gcloud run deploy medication-service   --source=.   --region=asia-southeast2   --allow-unauthenticated   --port=8002   --add-cloudsql-instances=methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=medication-service AND resource.labels.revision_name=medication-service-00004-d7k"   --limit=50   --format="value(textPayload)"
# Lihat db.py dulu
cat ~/praktcc/medication-service/app/services/db.py
cat > ~/praktcc/medication-service/app/services/db.py << 'EOF'
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import os
from dotenv import load_dotenv
load_dotenv()

DB_HOST = os.getenv("DB_HOST", "localhost")
DB_PORT = os.getenv("DB_PORT", "3306")
DB_USER = os.getenv("DB_USER", "root")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")
DB_NAME = os.getenv("DB_NAME", "medication_db")

# Cloud SQL Unix socket atau TCP biasa
if DB_HOST.startswith("/"):
    DATABASE_URL = f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@/{DB_NAME}?unix_socket={DB_HOST}&charset=utf8mb4"
elif DB_PASSWORD:
    DATABASE_URL = f"mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"
else:
    DATABASE_URL = f"mysql+pymysql://{DB_USER}@{DB_HOST}:{DB_PORT}/{DB_NAME}?charset=utf8mb4"

try:
    engine = create_engine(
        DATABASE_URL,
        pool_size=5,
        max_overflow=10,
        pool_pre_ping=True,
        pool_recycle=3600,
        echo=False
    )
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
except Exception as e:
    print(f"⚠ Warning: Could not create database engine: {e}")
    engine = None
    SessionLocal = None

Base = declarative_base()

def get_db():
    if SessionLocal is None:
        raise Exception("Database not available")
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
EOF

200~gcloud run deploy medication-service   --source=.   --region=asia-southeast2   --allow-unauthenticated   --port=8002   --set-env-vars="DB_HOST=/cloudsql/methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql,DB_USER=root,DB_PASSWORD=RootPass123secure,DB_NAME=medication_db,AUTH_SERVICE_URL=https://obatlansia-auth-service-25672599351.asia-southeast2.run.app,JWT_SECRET=rahasia123,GCP_PROJECT_ID=methodical-mesh-489706-a8,CORS_ORIGIN=*"   --add-cloudsql-instances=methodical-
gcloud run deploy medication-service   --source=.   --region=asia-southeast2   --allow-unauthenticated   --port=8002   --set-env-vars="DB_HOST=/cloudsql/methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql,DB_USER=root,DB_PASSWORD=RootPass123secure,DB_NAME=medication_db,AUTH_SERVICE_URL=https://obatlansia-auth-service-25672599351.asia-southeast2.run.app,JWT_SECRET=rahasia123,GCP_PROJECT_ID=methodical-mesh-489706-a8,CORS_ORIGIN=*"   --add-cloudsql-instances=methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql
curl https://medication-service-25672599351.asia-southeast2.run.app/health
cd ~/praktcc/frontend
gcloud app deploy app.yaml --quiet
sed -i 's/runtime: nodejs18/runtime: nodejs20/' ~/praktcc/frontend/app.yaml
gcloud app deploy app.yaml --quiet'

gcloud app deploy app.yaml --quiet
sed -i 's/runtime: nodejs20/runtime: nodejs22/' ~/praktcc/frontend/app.yaml
gcloud app deploy app.yaml --quiet
gcloud app browse
gcloud sql users create studiouser   --instance=obatlansia-mysql   --password=Studio123!
gcloud sql users list --instance=obatlansia-mysql
gcloud run services describe obatlansia-auth-service   --region=asia-southeast2   --format="value(spec.template.spec.containers[0].env)"
gcloud sql connect obatlansia-mysql --user=root --quiet
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=obatlansia-auth-service"   --limit=20   --format="value(textPayload)"   --freshness=10m
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=obatlansia-auth-service"   --limit=20   --format="value(textPayload)"   --freshness=10m
gcloud run services list --region=asia-southeast2
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=obatlansia-auth-service"   --limit=20   --format="value(textPayload)"   --freshness=1h
curl -X POST https://obatlansia-auth-service-25672599351.asia-southeast2.run.app/api/auth/register   -H "Content-Type: application/json"   -d '{"name":"Test User","email":"test@gmail.com","password":"Test123!"}'
200~gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=obatlansia-auth-service"   --limit=30   --format="value(textPayload)"   --freshness=5m~
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=obatlansia-auth-service"   --limit=30   --format="value(textPayload)"   --freshness=5m
gcloud run services update obatlansia-auth-service   --region=asia-southeast2   --set-env-vars="DB_HOST=/cloudsql/methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql,DB_USER=appuser,DB_PASSWORD=AppPass123secure,DB_NAME=auth_db"   --add-cloudsql-instances=methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql
curl -X POST https://obatlansia-auth-service-25672599351.asia-southeast2.run.app/api/auth/register   -H "Content-Type: application/json"   -d '{"name":"Test User","email":"test@gmail.com","password":"Test123!"}'
gcloud logging read "resource.type=cloud_run_revision AND resource.labels.service_name=obatlansia-auth-service"   --limit=20   --format="value(textPayload)"   --freshness=3m
gcloud run services update obatlansia-auth-service   --region=asia-southeast2   --set-env-vars="DB_HOST=localhost,DB_USER=appuser,DB_PASSWORD=AppPass123secure,DB_NAME=auth_db,DB_SOCKET_PATH=/cloudsql/methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql"   --add-cloudsql-instances=methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql
cat ~/praktcc/auth-service/src/config/database.js
find ~/praktcc/auth-service -name "*.js" | grep -i "db\|database\|config" | head -10
cat ~/praktcc/auth-service/setup-db.js
ls ~/praktcc/auth-service/src/
cat ~/praktcc/auth-service/src/services/database.js 2>/dev/null || cat ~/praktcc/auth-service/src/app.js
cat ~/praktcc/auth-service/src/models/User.js
cat > /tmp/patch_user.js << 'EOF'
const fs = require('fs');
const file = '/home/g123230227/praktcc/auth-service/src/models/User.js';
let content = fs.readFileSync(file, 'utf8');
content = content.replace(
  `    host: process.env.DB_HOST || 'localhost',
    port: parseInt(process.env.DB_PORT, 10) || 3306,
    dialect: 'mysql',`,
  `    host: process.env.DB_SOCKET_PATH ? '127.0.0.1' : (process.env.DB_HOST || 'localhost'),
    port: parseInt(process.env.DB_PORT, 10) || 3306,
    dialect: 'mysql',
    dialectOptions: process.env.DB_SOCKET_PATH ? { socketPath: process.env.DB_SOCKET_PATH } : {},`
);
fs.writeFileSync(file, content);
console.log('Done!');
EOF

node /tmp/patch_user.js
cd ~/praktcc/auth-service
gcloud run deploy obatlansia-auth-service   --source=.   --region=asia-southeast2   --allow-unauthenticated   --set-env-vars="DB_SOCKET_PATH=/cloudsql/methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql,DB_USER=appuser,DB_PASSWORD=AppPass123secure,DB_NAME=auth_db"   --add-cloudsql-instances=methodical-mesh-489706-a8:asia-southeast2:obatlansia-mysql
curl -X POST https://obatlansia-auth-service-25672599351.asia-southeast2.run.app/api/auth/register   -H "Content-Type: application/json"   -d '{"name":"Test User","email":"test2@gmail.com","password":"Test123!"}'
gcloud app browse
cat ~/praktcc/frontend/.env
# Update .env
cat > ~/praktcc/frontend/.env << 'EOF'
VITE_AUTH_SERVICE_URL=https://obatlansia-auth-service-25672599351.asia-southeast2.run.app
VITE_MEDICATION_SERVICE_URL=https://medication-service-25672599351.asia-southeast2.run.app
VITE_FIREBASE_API_KEY=AIzaSyBUM6Tk5jwMbe-c8BrTDCG-_oTR_0ynVkA
VITE_FIREBASE_AUTH_DOMAIN=projecttcc-e3405.firebaseapp.com
VITE_FIREBASE_PROJECT_ID=projecttcc-e3405
VITE_FIREBASE_STORAGE_BUCKET=projecttcc-e3405.firebasestorage.app
VITE_FIREBASE_MESSAGING_SENDER_ID=1084640948044
VITE_FIREBASE_APP_ID=1:1084640948044:web:9eb32bd5f842b83f4aa9e9
VITE_FIREBASE_VAPID_KEY=BG4TjIG4G0qUauBNaQHRGFKOvc0Zruzy3tAJC1uccIEbSNwFg_s8S5JQ5ltpeGxTk7f5zU34agz8fyxrrjGLs0w
EOF

# Rebuild
cd ~/praktcc/frontend
npm install
npm run build
# Redeploy
gcloud app deploy app.yaml --quiet
gcloud app browse
cat ~/praktcc/frontend/src/services/api.js
sed -i "s|? (import.meta.env.VITE_AUTH_SERVICE_URL || 'http://localhost:8001')|? ((import.meta.env.VITE_AUTH_SERVICE_URL || 'http://localhost:8001') + '/api/auth')|" ~/praktcc/frontend/src/services/api.js
npm run build
gcloud app deploy app.yaml --quiet
gcloud app browse
cat > ~/praktcc/frontend/src/services/api.js << 'APIEOF'
import axios from 'axios'
import toast from 'react-hot-toast'

const AUTH_BASE = import.meta.env.PROD 
  ? ((import.meta.env.VITE_AUTH_SERVICE_URL || 'http://localhost:8001') + '/api/auth')
  : '/api/auth'
  
const MED_BASE = import.meta.env.PROD 
  ? ((import.meta.env.VITE_MEDICATION_SERVICE_URL || 'http://localhost:8002') + '/api')
  : '/api'

const authApi = axios.create({
  baseURL: AUTH_BASE,
  headers: { 'Content-Type': 'application/json' },
  timeout: 15000,
})

const medApi = axios.create({
  baseURL: MED_BASE,
  headers: { 'Content-Type': 'application/json' },
  timeout: 15000,
})

const attachToken = (config) => {
  const token = localStorage.getItem('token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
}

authApi.interceptors.request.use(attachToken)
medApi.interceptors.request.use(attachToken)

const handleAuthError = (error) => {
  if (error.response?.status === 401) {
    localStorage.removeItem('token')
    localStorage.removeItem('user')
    window.location.href = '/login'
    toast.error('Sesi berakhir. Silakan login kembali.')
  }
  return Promise.reject(error)
}

authApi.interceptors.response.use((r) => r, handleAuthError)
medApi.interceptors.response.use((r) => r, handleAuthError)

export const authService = {
  register: (data) => authApi.post('/register', data),
  login: (data) => authApi.post('/login', data),
  logout: () => authApi.post('/logout'),
  getProfile: () => authApi.get('/profile'),
  updateProfile: (formData) => authApi.put('/profile', formData),
  getUsers: (params) => authApi.get('/users', { params }),
  deleteUser: (id) => authApi.delete(`/users/${id}`),
}

export const patientService = {
  create: (data) => medApi.post('/patients', data),
  getAll: (params) => medApi.get('/patients', { params }),
  getById: (id) => medApi.get(`/patients/${id}`),
  update: (id, formData) => medApi.put(`/patients/${id}`, formData),
  delete: (id) => medApi.delete(`/patients/${id}`),
}

export const medicationService = {
  create: (data) => medApi.post('/medications', data),
  getAll: (params) => medApi.get('/medications', { params }),
  update: (id, formData) => medApi.put(`/medications/${id}`, formData),
  delete: (id) => medApi.delete(`/medications/${id}`),
}

export const prescriptionService = {
  create: (data) => medApi.post('/prescriptions', data),
  getByPatient: (patientId, params) => medApi.get(`/prescriptions/patient/${patientId}`, { params }),
  update: (id, data) => medApi.put(`/prescriptions/${id}`, data),
}

export const reminderService = {
  create: (data) => medApi.post('/reminders', data),
  getByPatient: (patientId, params) => medApi.get(`/reminders/patient/${patientId}`, { params }),
  update: (id, data) => medApi.put(`/reminders/${id}`, data),
  delete: (id) => medApi.delete(`/reminders/${id}`),
}

export const logService = {
  create: (data) => medApi.post('/logs', data),
  getByPatient: (patientId, params) => medApi.get(`/logs/patient/${patientId}`, { params }),
}

export const dashboardService = {
  getStats: () => medApi.get('/dashboard/stats'),
}

export { authApi, medApi }
APIEOF

npm run build && gcloud app deploy app.yaml --quiet
gcloud app browse
curl -X POST https://obatlansia-auth-service-25672599351.asia-southeast2.run.app/api/auth/login   -H "Content-Type: application/json"   -d '{"email":"test2@gmail.com","password":"Test123!"}' | python3 -m json.tool
cat ~/praktcc/frontend/src/context/AuthContext.jsx
cat ~/praktcc/frontend/src/services/pushMessaging.js 2>/dev/null || cat ~/praktcc/frontend/src/services/notificationService.js
sed -i "s|await fetch('/api/notifications/token',|await fetch((import.meta.env.VITE_MEDICATION_SERVICE_URL || 'http://localhost:8002') + '/api/notifications/token',|" ~/praktcc/frontend/src/services/notificationService.js 2>/dev/null
cat > /tmp/fix_push.py << 'EOF'
import re
with open('/home/g123230227/praktcc/frontend/src/services/pushMessaging.js', 'r') as f:
    content = f.read()
content = content.replace(
    "await fetch('/api/notifications/token',",
    "await fetch((import.meta.env.VITE_MEDICATION_SERVICE_URL || 'http://localhost:8002') + '/api/notifications/token',"
)
with open('/home/g123230227/praktcc/frontend/src/services/pushMessaging.js', 'w') as f:
    f.write(content)
print('Done!')
EOF

python3 /tmp/fix_push.py
npm run build && gcloud app deploy app.yaml --quiet
gcloud app browse
