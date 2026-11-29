@echo off
echo Updating XSign repository...
git add .
set timestamp=%date% %time%
git commit -m "Auto-update: %timestamp%"
git push origin main
echo Repository updated successfully!
pause
