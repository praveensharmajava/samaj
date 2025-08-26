# HumHub Professional Networking Platform Setup Guide

## 🚀 Quick Start

This guide will help you set up HumHub as a professional networking platform similar to LinkedIn.

## 📋 System Requirements

### Minimum Requirements
- **PHP:** 8.1 or higher
- **Database:** MySQL 5.7+ or MariaDB 10.2+
- **Web Server:** Apache 2.4+ or Nginx 1.18+
- **Memory:** 512MB RAM minimum (2GB+ recommended)
- **Storage:** 1GB+ free space

### Required PHP Extensions
- ext-exif
- ext-intl
- ext-json
- ext-pdo
- ext-zip
- ext-curl
- ext-gd or ext-imagick
- ext-mbstring
- ext-openssl

## 🛠️ Installation Methods

### Method 1: Docker Setup (Recommended for Development)

1. **Create Docker Compose file:**
```yaml
version: '3.8'
services:
  humhub:
    image: humhub/humhub:latest
    ports:
      - "8080:80"
    volumes:
      - ./humhub_data:/var/www/localhost/htdocs/protected/config
      - ./humhub_uploads:/var/www/localhost/htdocs/uploads
    environment:
      - HUMHUB_DB_HOST=db
      - HUMHUB_DB_NAME=humhub
      - HUMHUB_DB_USER=humhub
      - HUMHUB_DB_PASSWORD=humhub_password
    depends_on:
      - db

  db:
    image: mysql:8.0
    environment:
      - MYSQL_ROOT_PASSWORD=root_password
      - MYSQL_DATABASE=humhub
      - MYSQL_USER=humhub
      - MYSQL_PASSWORD=humhub_password
    volumes:
      - mysql_data:/var/lib/mysql
    ports:
      - "3306:3306"

volumes:
  mysql_data:
```

2. **Start the containers:**
```bash
docker-compose up -d
```

3. **Access HumHub:**
   - Open http://localhost:8080
   - Follow the installation wizard

### Method 2: Manual Installation

1. **Install Dependencies:**
```bash
cd humhub
composer install --no-dev
```

2. **Set Permissions:**
```bash
chmod -R 755 protected/runtime
chmod -R 755 assets
chmod -R 755 uploads
```

3. **Configure Web Server:**

**Apache (.htaccess already included)**
```apache
<VirtualHost *:80>
    DocumentRoot /path/to/humhub
    ServerName your-domain.com
    
    <Directory /path/to/humhub>
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

**Nginx:**
```nginx
server {
    listen 80;
    server_name your-domain.com;
    root /path/to/humhub;
    index index.php;

    location / {
        try_files $uri $uri/ /index.php?$args;
    }

    location ~ \.php$ {
        fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
        fastcgi_index index.php;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }
}
```

4. **Create Database:**
```sql
CREATE DATABASE humhub CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'humhub'@'localhost' IDENTIFIED BY 'your_password';
GRANT ALL PRIVILEGES ON humhub.* TO 'humhub'@'localhost';
FLUSH PRIVILEGES;
```

5. **Run Installation:**
   - Navigate to your domain
   - Follow the web-based installation wizard

## 🏢 Professional Networking Configuration

### Essential Modules for LinkedIn-like Features

1. **Directory Module** - User and company directory
2. **Tasks Module** - Project collaboration
3. **Calendar Module** - Professional events
4. **Wiki Module** - Knowledge base
5. **Custom Fields Module** - Professional profile fields
6. **Mail Module** - Professional messaging
7. **Files Module** - Document sharing
8. **Polls Module** - Professional surveys

### Installation Commands for Modules
```bash
# Install via Marketplace (recommended)
# Or manually download and place in protected/modules/

# Enable modules via Admin Panel > Modules
```

## 🎨 Professional Customization

### Custom Profile Fields
Add these professional fields via Admin Panel > Users > Profile Fields:

- Job Title
- Company
- Industry
- Years of Experience
- Skills
- Education
- Certifications
- LinkedIn Profile
- Portfolio URL

### Space Templates
Create default spaces for:
- Industry Groups
- Company Pages
- Professional Development
- Job Board
- Networking Events

## 🔧 Advanced Configuration

### Email Configuration
Edit `protected/config/common.php`:
```php
return [
    'components' => [
        'mailer' => [
            'class' => 'yii\symfonymailer\Mailer',
            'transport' => [
                'scheme' => 'smtp',
                'host' => 'your-smtp-host.com',
                'username' => 'your-email@domain.com',
                'password' => 'your-password',
                'port' => 587,
                'encryption' => 'tls',
            ],
        ],
    ],
];
```

### Performance Optimization
```php
// In protected/config/common.php
'components' => [
    'cache' => [
        'class' => 'yii\redis\Cache',
        'redis' => [
            'hostname' => 'localhost',
            'port' => 6379,
            'database' => 0,
        ]
    ],
    'queue' => [
        'class' => 'yii\queue\redis\Queue',
        'redis' => 'redis',
    ],
],
```

## 🔒 Security Best Practices

1. **SSL Certificate:** Always use HTTPS in production
2. **Regular Updates:** Keep HumHub and modules updated
3. **Strong Passwords:** Enforce password policies
4. **Backup Strategy:** Regular database and file backups
5. **Firewall:** Restrict access to admin areas

## 📱 Mobile Optimization

HumHub is responsive by default, but for better mobile experience:

1. Enable PWA features
2. Configure push notifications
3. Optimize images and assets
4. Test on various devices

## 🚀 Going Live

### Pre-Launch Checklist
- [ ] SSL certificate installed
- [ ] Email configuration tested
- [ ] Backup system in place
- [ ] Performance optimization applied
- [ ] Security measures implemented
- [ ] Professional modules installed
- [ ] Custom branding applied
- [ ] User roles and permissions configured

### Launch Steps
1. Point domain to server
2. Update base URL in settings
3. Configure CDN (optional)
4. Set up monitoring
5. Create initial content and users

## 🆘 Troubleshooting

### Common Issues

**Installation fails:**
- Check PHP version and extensions
- Verify database credentials
- Check file permissions

**Performance issues:**
- Enable caching
- Optimize database
- Use CDN for static assets

**Email not working:**
- Test SMTP settings
- Check firewall rules
- Verify DNS records

## 📚 Additional Resources

- [Official Documentation](https://docs.humhub.org/)
- [Community Forum](https://community.humhub.com/)
- [Module Marketplace](https://marketplace.humhub.com/)
- [GitHub Repository](https://github.com/humhub/humhub)

## 🤝 Support

For professional support and customization:
- HumHub Professional Services
- Community Forum
- GitHub Issues
- Professional Development Services

---

**Next Steps:** Follow the Docker setup or manual installation, then proceed with professional networking customization!
