# LDU Temporary System - Setup Guide

## Overview
This is a full-stack application for managing job analysis and nominations with role-based access control. The project has been cleaned of all external branding and is ready for deployment.

## Technology Stack
- **Frontend**: React, Tailwind CSS, Radix UI components
- **Backend**: Python FastAPI, MongoDB, JWT authentication
- **Database**: MongoDB

## Prerequisites
- Node.js (v14 or higher)
- Python (v3.8 or higher)
- MongoDB (v4.4 or higher) - local or remote instance
- npm or yarn package manager

## Project Structure
```
├── backend/                 # FastAPI backend server
│   ├── server.py           # Main application file
│   ├── requirements.txt     # Python dependencies
│   ├── tests/              # Backend tests
│   └── .env               # Backend environment variables
├── frontend/               # React frontend application
│   ├── src/               # Source files
│   ├── public/            # Static files
│   ├── package.json       # Node dependencies
│   └── .env              # Frontend environment variables
```

## Setup Instructions

### 1. Clone/Extract the Project
The project is already in your downloads folder:
```
LDU-Temporary-System-try-main
```

### 2. Backend Setup

#### Step 2.1: Install Python Dependencies
```bash
cd backend
pip install -r requirements.txt
```

#### Step 2.2: Configure Environment Variables
Edit `backend/.env` file (already created with defaults):
```env
MONGO_URL=mongodb://localhost:27017
DB_NAME=ldu_db
JWT_SECRET=your_jwt_secret_key_change_this_in_production
ADMIN_EMAIL=admin@example.com
ADMIN_PASSWORD=admin123
FRONTEND_URL=http://localhost:3000
PORT=8000
```

**Important**: 
- Change `JWT_SECRET` to a strong random value in production
- Update `MONGO_URL` if using a remote MongoDB instance
- Ensure MongoDB is running before starting the backend

#### Step 2.3: Start MongoDB
If running MongoDB locally:
```bash
# Windows
mongod

# macOS/Linux
brew services start mongodb-community
```

Or use Docker:
```bash
docker run -d -p 27017:27017 --name mongodb mongo:latest
```

#### Step 2.4: Run Backend Server
```bash
cd backend
python -m uvicorn server:app --reload --host 0.0.0.0 --port 8000
```

The backend will be available at: `http://localhost:8000`

### 3. Frontend Setup

#### Step 3.1: Install Node Dependencies
```bash
cd frontend
npm install
# or
yarn install
```

#### Step 3.2: Configure Environment Variables
Edit `frontend/.env` file (already created with defaults):
```env
REACT_APP_BACKEND_URL=http://localhost:8000
REACT_APP_NAME=LDU System
```

#### Step 3.3: Start Development Server
```bash
cd frontend
npm start
# or
yarn start
```

The frontend will open at: `http://localhost:3000`

## Default User Accounts

### HRDD Admin
- Email: `admin@example.com`
- Password: `admin123`
- Role: HRDD

### Supervisor
- Email: `supervisor@example.com`
- Password: `super123`
- Role: Supervisor

### Regular User
- Email: `user@example.com`
- Password: `user123`
- Role: User

> **Security Note**: Change these credentials immediately in production!

## Running Tests

### Backend Tests
```bash
cd backend
python -m pytest tests/backend_test.py -v
```

## Environment-Specific Configurations

### Development
- Backend: `http://localhost:8000`
- Frontend: `http://localhost:3000`
- Database: Local MongoDB

### Production
Before deploying to production, ensure:

1. **Backend**:
   - Change `JWT_SECRET` to a strong value
   - Update `MONGO_URL` to production MongoDB instance
   - Update `FRONTEND_URL` for CORS
   - Set appropriate Python logging levels

2. **Frontend**:
   - Update `REACT_APP_BACKEND_URL` to production backend URL
   - Run `npm run build` to create optimized build
   - Deploy static files to web server

3. **Database**:
   - Enable MongoDB authentication
   - Configure backups
   - Use connection pooling

## Common Issues and Solutions

### Port Already in Use
If port 3000 or 8000 is already in use:
```bash
# Change frontend port
PORT=3001 npm start

# Change backend port
python -m uvicorn server:app --port 8001
```

### MongoDB Connection Error
- Verify MongoDB is running
- Check `MONGO_URL` in `.env` file
- Ensure correct MongoDB connection string format

### CORS Errors
- Verify `FRONTEND_URL` matches your frontend URL in `backend/.env`
- Verify `REACT_APP_BACKEND_URL` matches your backend URL in `frontend/.env`

### Module Not Found Errors
- Clear node_modules: `rm -rf node_modules && npm install`
- Reinstall Python packages: `pip install --force-reinstall -r requirements.txt`

## API Endpoints

### Authentication
- `POST /api/auth/login` - User login
- `POST /api/auth/register` - User registration
- `POST /api/auth/logout` - User logout
- `GET /api/auth/me` - Get current user info

### Forms (Primary functionality)
- `GET /api/forms` - Get all forms
- `POST /api/forms` - Create new form
- `GET /api/forms/{id}` - Get specific form
- `PUT /api/forms/{id}` - Update form
- `DELETE /api/forms/{id}` - Delete form

### Submissions
- `GET /api/submissions` - Get all submissions
- `POST /api/forms/{id}/submit` - Submit form
- `GET /api/submissions/{id}` - Get specific submission

## Deployment Options

### Heroku
1. Create Heroku app
2. Add MongoDB add-on
3. Set environment variables in Heroku dashboard
4. Deploy using Git

### AWS (EC2 + MongoDB Atlas)
1. Launch EC2 instance
2. Install Node.js and Python
3. Clone repository
4. Configure environment variables
5. Use PM2 for process management

### Docker
Build and run using Docker (Dockerfile templates can be added as needed)

## Additional Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [React Documentation](https://react.dev/)
- [MongoDB Documentation](https://docs.mongodb.com/)
- [Tailwind CSS Documentation](https://tailwindcss.com/)

## Support and Troubleshooting

For detailed logs:
- Backend: Check console output when running uvicorn
- Frontend: Check browser console (F12)
- Database: Check MongoDB logs

## Changes Made from Original

This version has had the following changes:
- ✅ Removed all "Emergent" branding and references
- ✅ Updated database name to `ldu_db`
- ✅ Updated page title and meta descriptions
- ✅ Removed external scripts and badges
- ✅ Created `.env` files for easy configuration
- ✅ Updated backend default URL to localhost

The project is now fully generic and ready for production deployment under your own branding!
