const {pool}=require('../config/database');
exports.findByEmail=async email=>{const [r]=await pool.execute('SELECT * FROM users WHERE email=?',[email]);return r[0]||null;};
exports.create=async u=>{const [r]=await pool.execute('INSERT INTO users(name,email,password_hash,role,department) VALUES(?,?,?,?,?)',[u.name,u.email,u.hash,u.role,u.department||null]);return r.insertId;};
