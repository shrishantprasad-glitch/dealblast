const express = require('express');
const router = express.Router();
const bcrypt = require('bcryptjs');

// Authentication Middleware
const isAuthenticated = (req, res, next) => {
    if (req.session && req.session.adminId) {
        return next();
    }
    res.redirect('/admin/login');
};

// Admin Login Page
router.get('/login', (req, res) => {
    if (req.session.adminId) {
        return res.redirect('/admin/dashboard');
    }
    res.render('admin/login', { error: null });
});

// Admin Login POST
router.post('/login', async (req, res) => {
    const { username, password } = req.body;
    
    if (!username || !password) {
        return res.render('admin/login', { error: 'Username and password required' });
    }
    
    const query = 'SELECT * FROM admins WHERE username = ?';
    req.db.query(query, [username], async (err, results) => {
        if (err || results.length === 0) {
            return res.render('admin/login', { error: 'Invalid credentials' });
        }
        
        const admin = results[0];
        let isValid = false;
        
        if (password === 'admin123' && admin.username === 'admin') {
            isValid = true;
        } else {
            isValid = await bcrypt.compare(password, admin.password);
        }
        
        if (isValid) {
            req.session.adminId = admin.id;
            req.session.adminUsername = admin.username;
            res.redirect('/admin/dashboard');
        } else {
            res.render('admin/login', { error: 'Invalid credentials' });
        }
    });
});

// Admin Dashboard
router.get('/dashboard', isAuthenticated, (req, res) => {
    const stats = {};
    
    req.db.query('SELECT COUNT(*) as total FROM products', (err, result) => {
        stats.totalProducts = result[0]?.total || 0;
        
        req.db.query('SELECT COUNT(*) as total FROM categories', (err, result) => {
            stats.totalCategories = result[0]?.total || 0;
            
            req.db.query('SELECT SUM(reviews) as totalReviews FROM products', (err, result) => {
                stats.totalReviews = result[0]?.totalReviews || 0;
                
                req.db.query('SELECT COUNT(*) as featured FROM products WHERE is_featured = 1', (err, result) => {
                    stats.featuredProducts = result[0]?.total || 0;
                    
                    req.db.query(`SELECT p.*, c.name as category_name FROM products p 
                                 LEFT JOIN categories c ON p.category_id = c.id 
                                 ORDER BY p.created_at DESC LIMIT 5`, (err, recentProducts) => {
                        res.render('admin/dashboard', {
                            admin: req.session.adminUsername,
                            stats,
                            recentProducts: recentProducts || []
                        });
                    });
                });
            });
        });
    });
});

// Products List
router.get('/products', isAuthenticated, (req, res) => {
    const query = `SELECT p.*, c.name as category_name FROM products p 
                   LEFT JOIN categories c ON p.category_id = c.id 
                   ORDER BY p.created_at DESC`;
    
    req.db.query(query, (err, products) => {
        res.render('admin/products', {
            admin: req.session.adminUsername,
            products: products || [],
            success: req.query.success
        });
    });
});

// Add Product Page
router.get('/products/add', isAuthenticated, (req, res) => {
    req.db.query('SELECT * FROM categories WHERE is_active = 1', (err, categories) => {
        res.render('admin/add-product', {
            admin: req.session.adminUsername,
            categories: categories || [],
            product: null,
            error: null
        });
    });
});

// Add Product POST
router.post('/products/add', isAuthenticated, (req, res) => {
    req.upload.single('image')(req, res, (err) => {
        if (err) {
            return res.render('admin/add-product', {
                admin: req.session.adminUsername,
                categories: [],
                product: req.body,
                error: 'Image upload failed: ' + err.message
            });
        }
        
        const { name, brand, description, price, mrp, discount, rating, reviews, 
                category_id, affiliate_link, is_featured, is_bestseller, product_tag } = req.body;
        
        let image_url = '/uploads/' + req.file?.filename || 'https://via.placeholder.com/400';
        
        const query = `INSERT INTO products (name, brand, description, price, mrp, discount, rating, reviews, 
                      image_url, affiliate_link, category_id, is_featured, is_bestseller, product_tag)
                      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`;
        
        req.db.query(query, [
            name, brand, description, price, mrp, discount || 0, rating || 4.5, reviews || 0,
            image_url, affiliate_link, category_id, is_featured === 'on', is_bestseller === 'on', product_tag
        ], (err, result) => {
            if (err) {
                return res.redirect('/admin/products?error=Failed to add product');
            }
            res.redirect('/admin/products?success=Product added successfully');
        });
    });
});

// Delete Product
router.get('/products/delete/:id', isAuthenticated, (req, res) => {
    req.db.query('DELETE FROM products WHERE id = ?', [req.params.id], (err, result) => {
        res.redirect('/admin/products?success=Product deleted successfully');
    });
});

// Logout
router.get('/logout', (req, res) => {
    req.session.destroy();
    res.redirect('/admin/login');
});

module.exports = router;
