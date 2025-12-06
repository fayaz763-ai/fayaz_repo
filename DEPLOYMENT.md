# Deployment Guide - Render.com (Free Tier)

This guide will help you deploy your Bakery Manager Rails application to Render.com for free.

## Prerequisites

1. A GitHub account (free)
2. A Render.com account (free) - Sign up at https://render.com
3. Your code pushed to a GitHub repository

## Step 1: Push Your Code to GitHub

If you haven't already, push your code to GitHub:

```bash
# Initialize git if not already done
git init
git add .
git commit -m "Initial commit - Ready for deployment"

# Create a new repository on GitHub, then:
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
git branch -M main
git push -u origin main
```

## Step 2: Set Up Render.com Account

1. Go to https://render.com and sign up (free)
2. Connect your GitHub account when prompted

## Step 3: Create PostgreSQL Database

1. In Render dashboard, click **"New +"** → **"PostgreSQL"**
2. Configure:
   - **Name**: `demoapp-db`
   - **Database**: `demoapp_production`
   - **User**: `demoapp`
   - **Plan**: **Free**
   - **Region**: Choose closest to you
3. Click **"Create Database"**
4. **Important**: Copy the **Internal Database URL** (you'll need this)

## Step 4: Deploy Web Service

### Option A: Using render.yaml (Recommended - Automatic Setup)

1. In Render dashboard, click **"New +"** → **"Blueprint"**
2. Connect your GitHub repository
3. Render will detect `render.yaml` and set everything up automatically
4. You'll need to add the `RAILS_MASTER_KEY`:
   - Go to your web service → **Environment**
   - Add environment variable:
     - **Key**: `RAILS_MASTER_KEY`
     - **Value**: Copy from `config/master.key` file in your project
5. Click **"Save Changes"** - Render will redeploy

### Option B: Manual Setup

1. In Render dashboard, click **"New +"** → **"Web Service"**
2. Connect your GitHub repository
3. Configure:
   - **Name**: `demoapp`
   - **Environment**: `Ruby`
   - **Region**: Same as database
   - **Branch**: `main`
   - **Root Directory**: (leave empty)
   - **Build Command**: `bundle install && bundle exec rails assets:precompile`
   - **Start Command**: `bundle exec puma -C config/puma.rb`
   - **Plan**: **Free**

4. **Environment Variables** - Add these:
   - `RAILS_ENV` = `production`
   - `RAILS_MASTER_KEY` = (copy from `config/master.key`)
   - `DATABASE_URL` = (Internal Database URL from Step 3)

5. Click **"Create Web Service"**

## Step 5: Run Database Migrations

After the first deployment:

1. Go to your web service in Render dashboard
2. Click **"Shell"** tab
3. Run:
   ```bash
   bundle exec rails db:migrate
   bundle exec rails db:seed  # Optional: Load sample data
   ```

## Step 6: Access Your Application

Once deployed, Render will provide a URL like:
`https://demoapp-xxxx.onrender.com`

Your application should now be live!

## Troubleshooting

### If deployment fails:

1. **Check Build Logs**: Go to your service → **Logs** tab
2. **Common Issues**:
   - Missing `RAILS_MASTER_KEY`: Add it in Environment variables
   - Database connection errors: Verify `DATABASE_URL` is correct
   - Asset compilation errors: Check build logs

### To view logs:
```bash
# In Render dashboard → Your Service → Logs tab
```

### To run Rails console:
```bash
# In Render dashboard → Your Service → Shell tab
bundle exec rails console
```

## Free Tier Limitations

- **Spins down after 15 minutes** of inactivity (free tier)
- First request after spin-down may take 30-60 seconds
- **512 MB RAM** limit
- **0.1 CPU** limit
- Database: **1 GB storage**, **90 days retention**

## Upgrading (Optional)

If you need:
- No spin-downs → Upgrade to Starter plan ($7/month)
- More resources → Upgrade to Standard plan ($25/month)

## Alternative: Railway.app (Also Free)

Railway.app also offers free hosting:

1. Sign up at https://railway.app
2. Connect GitHub repository
3. Add PostgreSQL database
4. Deploy automatically

## Alternative: Fly.io (Also Free)

Fly.io offers free tier:

1. Install Fly CLI: `curl -L https://fly.io/install.sh | sh`
2. Sign up: `fly auth signup`
3. Launch: `fly launch`
4. Deploy: `fly deploy`

## Notes

- Your app will be accessible via HTTPS automatically
- Environment variables are secure and encrypted
- Database backups are automatic (on paid plans)
- Free tier is perfect for demos and small projects

## Support

- Render Docs: https://render.com/docs
- Render Community: https://community.render.com
- Railway Docs: https://docs.railway.app
- Fly.io Docs: https://fly.io/docs



