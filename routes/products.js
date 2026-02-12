const express = require('express');
const router = express.Router();

// Homepage
router.get('/', (req, res) => {
    const db = req.db;
    
    db.query('SELECT * FROM categories WHERE is_active = 1 LIMIT 8', (err, categories) => {
        db.query('SELECT * FROM products WHERE is_featured = 1 ORDER BY rating DESC LIMIT 10', (err, featured) => {
            db.query('SELECT * FROM products WHERE is_bestseller = 1 ORDER BY reviews DESC LIMIT 4', (err, bestsellers) => {
                db.query(`SELECT p.* FROM products p JOIN categories c ON p.category_id = c.id 
                         WHERE c.name IN ('Electronics', 'Mobiles') LIMIT 10`, (err, electronics) => {
                    db.query(`SELECT p.* FROM products p JOIN categories c ON p.category_id = c.id 
                             WHERE c.name IN ('Fashion', 'Shoes', 'Watches') LIMIT 10`, (err, fashion) => {
                        db.query('SELECT * FROM products WHERE discount >= 50 ORDER BY discount DESC LIMIT 5', (err, hotDeals) => {
                            res.render('index', {
                                categories: categories || [],
                                featuredProducts: featured || [],
                                bestsellers: bestsellers || [],
                                electronics: electronics || [],
                                fashion: fashion || [],
                                hotDeals: hotDeals || []
                            });
                        });
                    });
                });
            });
        });
    });
});

// Category Page
router.get('/category/:id', (req, res) => {
    req.db.query(`SELECT p.*, c.name as category_name FROM products p 
                  JOIN categories c ON p.category_id = c.id
                  WHERE p.category_id = ? ORDER BY p.created_at DESC`, [req.params.id], (err, products) => {
        req.db.query('SELECT * FROM categories WHERE id = ?', [req.params.id], (err, category) => {
            res.render('category', {
                category: category?.[0] || { name: 'Category' },
                products: products || []
            });
        });
    });
});

// Search
router.get('/search', (req, res) => {
    const query = req.query.q || '';
    req.db.query(`SELECT * FROM products WHERE name LIKE ? OR brand LIKE ? 
                  ORDER BY rating DESC`, [`%${query}%`, `%${query}%`], (err, products) => {
        res.render('search', {
            query,
            products: products || [],
            count: products?.length || 0
        });
    });
});

// Affiliate Link
router.get('/go/:id', (req, res) => {
    req.db.query('SELECT affiliate_link FROM products WHERE id = ?', [req.params.id], (err, results) => {
        if (results?.length > 0) {
            res.redirect(results[0].affiliate_link);
        } else {
            res.redirect('/');
        }
    });
});

module.exports = router;
