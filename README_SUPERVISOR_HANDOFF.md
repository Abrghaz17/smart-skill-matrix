# Smart Skill Matrix - Supervisor Handoff Guide

## 🎯 Project Overview
This is a complete Smart Skill Matrix application with frontend, backend, email service, and PostgreSQL database. The entire project is containerized with Docker for easy deployment and development.

## 📦 What's Included

### Services
- **Frontend**: React application (http://localhost:3000)
- **Backend**: Node.js API server (http://localhost:5000)
- **Email Service**: Email microservice (http://localhost:3001)
- **Database**: PostgreSQL with complete schema and sample data (localhost:5432)
- **Redis**: Caching and session storage (localhost:6379)

### Database
- Complete schema with all tables, indexes, functions, and triggers
- Sample data including users, departments, teams, skills, objectives
- All migration tables and advanced features included

## 🚀 Quick Start

### Prerequisites
1. **Docker Desktop** installed and running
2. **Git** for cloning the repository

### Step 1: Clone the Repository
```bash
git clone <repository-url>
cd smart_skill_matrix
```

### Step 2: Configure Environment
```bash
# Copy environment template
cp env.example .env

# Edit configuration if needed (optional)
nano .env
```

### Step 3: Start the Application
```bash
# Start all services
docker-compose up --build

# Or run in background
docker-compose up --build -d
```

### Step 4: Access the Application
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **Email Service**: http://localhost:3001

## 🔑 Default Login Credentials

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@smartskill.com | 12345678 |
| Manager | jean.dupont@smartskill.com | 12345678 |
| Employee | alex.johnson@smartskill.com | 12345678 |

## 🛠️ Development Commands

### Start/Stop Services
```bash
# Start all services
docker-compose up

# Start in background
docker-compose up -d

# Stop services
docker-compose down

# Stop and remove volumes (WARNING: Deletes all data)
docker-compose down -v
```

### View Logs
```bash
# View all logs
docker-compose logs

# View specific service logs
docker-compose logs backend
docker-compose logs frontend
docker-compose logs postgres

# Follow logs in real-time
docker-compose logs -f backend
```

### Access Services
```bash
# Access backend container
docker-compose exec backend sh

# Access database
docker-compose exec postgres psql -U postgres -d smart_skill_matrix

# Access frontend container
docker-compose exec frontend sh
```

### Rebuild Services
```bash
# Rebuild all services
docker-compose build

# Rebuild specific service
docker-compose build backend

# Rebuild and restart
docker-compose up --build backend
```

## 🗄️ Database Management

### Backup Database
```bash
# Create backup
./scripts/dump-database.sh

# Or on Windows
scripts\dump-database.bat
```

### Restore Database
```bash
# Restore from backup
./scripts/restore-database.sh backups/backup_20240101_120000.sql

# Or on Windows
scripts\restore-database.bat backups\backup_20240101_120000.sql
```

### Export/Import Docker Volumes
```bash
# Export volume
./scripts/export-volume.sh smart_skill_matrix_postgres_data

# Import volume
./scripts/import-volume.sh smart_skill_matrix_postgres_data backups/volumes/volume_smart_skill_matrix_postgres_data_20240101_120000.tar.gz
```

## 📁 Project Structure

```
smart_skill_matrix/
├── backend/                 # Node.js API server
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── config/             # Database and app configuration
│   ├── routes/             # API routes
│   ├── middleware/         # Authentication middleware
│   ├── validation/         # Input validation schemas
│   ├── scripts/            # Database migration and seeding
│   └── uploads/            # File uploads
├── frontend/               # React application
│   ├── Dockerfile
│   ├── nginx.conf
│   ├── .dockerignore
│   ├── src/                # React source code
│   └── public/             # Static assets
├── mails/                  # Email microservice
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── services/           # Email services
│   ├── templates/          # Email templates
│   └── logs/               # Email logs
├── database/               # Database initialization
│   ├── init-db-complete.sql
│   └── init-db.sql
├── scripts/                # Utility scripts
│   ├── dump-database.sh
│   ├── dump-database.bat
│   ├── restore-database.sh
│   ├── restore-database.bat
│   ├── export-volume.sh
│   └── import-volume.sh
├── docker-compose.yml      # Main orchestration file
├── env.example            # Environment template
└── README_SUPERVISOR_HANDOFF.md
```

## 🔧 Configuration

### Environment Variables
Key environment variables in `.env`:

```bash
# Database
DB_HOST=postgres
DB_PORT=5432
DB_NAME=smart_skill_matrix
DB_USER=postgres
DB_PASSWORD=admin

# JWT Secrets (CHANGE IN PRODUCTION!)
JWT_SECRET=your_super_secret_jwt_key_here_change_in_production
JWT_REFRESH_SECRET=your_super_secret_refresh_key_here_change_in_production

# Email (Update with your SMTP settings)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
```

### Mails Folder
The `mails` folder contains:
- Email templates and services
- Email configuration
- Logging setup
- It's mounted as read-only in both backend and email service containers

## 🚨 Important Notes

### Security
1. **Change JWT secrets** before deploying to production
2. **Update database passwords** for production
3. **Configure proper SMTP settings** for email functionality
4. **Review file upload settings** for security

### Data Persistence
- Database data is stored in Docker volumes
- File uploads are stored in Docker volumes
- Email logs are stored in Docker volumes
- Use the provided scripts to backup/restore data

### Development Workflow
1. Make changes to code
2. Rebuild affected services: `docker-compose build <service>`
3. Restart services: `docker-compose restart <service>`
4. Test changes
5. Commit changes to git

## 🐛 Troubleshooting

### Common Issues

#### Port Conflicts
```bash
# Check what's using ports
netstat -tulpn | grep :3000
netstat -tulpn | grep :5000

# Kill processes using ports
sudo kill -9 <PID>
```

#### Database Connection Issues
```bash
# Check if database is running
docker-compose ps

# Check database logs
docker-compose logs postgres

# Restart database
docker-compose restart postgres
```

#### Frontend Not Loading
```bash
# Check if backend is running
docker-compose logs backend

# Check if frontend can reach backend
docker-compose exec frontend curl http://backend:5000/health
```

#### Permission Issues (Linux)
```bash
# Fix file permissions
sudo chown -R $USER:$USER .

# Fix Docker permissions
sudo chmod 666 /var/run/docker.sock
```

### Health Checks
```bash
# Check service health
docker-compose ps

# All services should show "healthy" status
```

## 📞 Support

If you encounter issues:

1. Check the logs: `docker-compose logs`
2. Verify all services are healthy: `docker-compose ps`
3. Check the troubleshooting section above
4. Ensure all prerequisites are installed correctly

## 🎯 Next Steps

1. **Review the codebase** and understand the architecture
2. **Test all functionality** using the provided credentials
3. **Configure email settings** for notifications
4. **Set up your development environment** preferences
5. **Start making changes** and rebuilding services as needed

## 📋 Checklist for Handoff

- [ ] Docker Desktop installed and running
- [ ] Repository cloned successfully
- [ ] Environment file copied and configured
- [ ] All services started successfully
- [ ] Frontend accessible at http://localhost:3000
- [ ] Backend API accessible at http://localhost:5000
- [ ] Database accessible and contains sample data
- [ ] Login with provided credentials works
- [ ] All services show "healthy" status
- [ ] Backup/restore scripts tested
- [ ] Development workflow understood

---

**The project is ready for development! 🚀**

All services are containerized, the database includes complete schema and sample data, and everything is configured to run with a single command.
