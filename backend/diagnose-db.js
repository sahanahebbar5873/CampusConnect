// =============================================
// diagnose-db.js
// Put this file in your BACKEND folder (next to server.js), then run:
//     node diagnose-db.js
// It reads the same .env your server uses and reports exactly what is
// missing from the database.
// =============================================

require('dotenv').config();
const mysql = require('mysql2/promise');

const expected = {
    students: ['student_id', 'name', 'email', 'password_hash', 'department', 'year_of_study'],
    organizers: ['organizer_id', 'name', 'email', 'password_hash', 'department'],
    admins: ['admin_id', 'name', 'email', 'password_hash'],
    venues: ['venue_id', 'venue_name', 'location', 'capacity', 'map_url', 'is_active'],
    events: [
        'event_id', 'title', 'description', 'category', 'event_date', 'event_time',
        'venue', 'capacity', 'fee', 'registration_deadline', 'rules', 'status', 'organizer_id'
    ],
    registrations: ['registration_id', 'student_id', 'event_id', 'registration_date', 'status'],
    feedback: ['feedback_id', 'student_id', 'event_id', 'rating', 'comments', 'submitted_at']
};

(async () => {
    const config = {
        host: process.env.DB_HOST || 'localhost',
        port: Number(process.env.DB_PORT || 3306),
        user: process.env.DB_USER || 'root',
        password: process.env.DB_PASSWORD || process.env.DB_PASS || '',
        database: process.env.DB_NAME || process.env.DB_DATABASE || 'campus_events'
    };

    console.log('\nConnecting with:');
    console.log(`  host=${config.host}  port=${config.port}  user=${config.user}  database=${config.database}\n`);

    let conn;

    try {
        conn = await mysql.createConnection(config);
    } catch (error) {
        console.log('CONNECTION FAILED:', error.code, '-', error.message);
        console.log('\nCheck DB_HOST, DB_USER, DB_PASSWORD and DB_NAME in your .env file.');
        process.exit(1);
    }

    const [[current]] = await conn.query('SELECT DATABASE() AS db');
    console.log('Connected to database:', current.db, '\n');

    const [tableRows] = await conn.query('SHOW TABLES');
    const existing = tableRows.map(row => Object.values(row)[0]);

    console.log('Tables found in this database:');
    console.log('  ' + (existing.length ? existing.join(', ') : '(none)') + '\n');

    let problems = 0;

    for (const [table, columns] of Object.entries(expected)) {
        if (!existing.includes(table)) {
            console.log(`MISSING TABLE : ${table}`);
            problems++;
            continue;
        }

        const [colRows] = await conn.query(`SHOW COLUMNS FROM \`${table}\``);
        const have = colRows.map(c => c.Field);
        const missing = columns.filter(c => !have.includes(c));

        if (missing.length) {
            console.log(`TABLE ${table}: missing columns -> ${missing.join(', ')}`);
            problems++;
        } else {
            const [[count]] = await conn.query(`SELECT COUNT(*) AS n FROM \`${table}\``);
            console.log(`OK            : ${table} (${count.n} rows)`);
        }
    }

    const unexpected = existing.filter(t => !expected[t]);

    if (unexpected.length) {
        console.log('\nExtra tables not in your schema:', unexpected.join(', '));
    }

    console.log(
        problems
            ? `\n${problems} problem(s) found. Re-run schema.sql on THIS database, or fix DB_NAME in .env.`
            : '\nDatabase structure looks correct.\nIf the error continues, your route code queries a table that is not listed above.'
    );

    await conn.end();
})();
