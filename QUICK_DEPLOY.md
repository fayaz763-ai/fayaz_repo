# Quick Deployment Guide - Render.com

## 🚀 Fast Track Deployment (5 minutes)

### Step 1: Push to GitHub
```bash
git add .
git commit -m "Ready for deployment"
git push origin main
```

### Step 2: Deploy on Render.com

1. **Sign up**: https://render.com (free)
2. **Connect GitHub**: Link your account
3. **Create Blueprint**: 
   - Click "New +" → "Blueprint"
   - Select your repository
   - Render will auto-detect `render.yaml`
   - Click "Apply"

4. **Add Master Key**:
   - Go to your web service → Environment tab
   - Add: `RAILS_MASTER_KEY` = `YOUR_MASTER_KEY_HERE`
   - Get your key: `cat config/master.key` (run locally)

5. **Wait for deployment** (~5-10 minutes)

### Step 3: Run Migrations

After first deployment:
- Go to your service → Shell tab
- Run: `bundle exec rails db:migrate`
- Optional: `bundle exec rails db:seed`

### ✅ Done! Your app is live at: `https://your-app.onrender.com`

---

## 🔑 Getting Your Master Key

Run this locally:
```bash
cat config/master.key
```

Copy the output and paste it as `RAILS_MASTER_KEY` in Render environment variables.

---

## 📝 What Was Changed for Deployment

✅ Created `Procfile` - Tells Render how to run your app
✅ Updated `database.yml` - Added PostgreSQL support for production
✅ Updated `Gemfile` - Added PostgreSQL gem for production
✅ Created `render.yaml` - Auto-configuration for Render
✅ Created `.renderignore` - Excludes unnecessary files

---

## 🆘 Troubleshooting

**Build fails?**
- Check logs in Render dashboard
- Verify `RAILS_MASTER_KEY` is set correctly
- Ensure `DATABASE_URL` is connected

**Database errors?**
- Make sure PostgreSQL database is created first
- Run migrations: `bundle exec rails db:migrate`

**App spins down?**
- Free tier spins down after 15 min inactivity
- First request after spin-down takes 30-60 seconds
- This is normal for free tier!

---

## 🎯 Next Steps

1. **Custom Domain** (optional): Add in Render → Settings → Custom Domain
2. **Environment Variables**: Add any secrets in Environment tab
3. **Monitoring**: Check logs and metrics in Render dashboard

---

**Need help?** Check `DEPLOYMENT.md` for detailed instructions.



