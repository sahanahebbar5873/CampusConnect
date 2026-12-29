const {pool}=require('../config/database');
exports.list=async search=>{const t=`%${search||''}%`;const [r]=await pool.execute("SELECT * FROM events WHERE status='approved' AND (title LIKE ? OR category LIKE ?) ORDER BY event_date,start_time",[t,t]);return r;};
exports.find=async id=>{const [r]=await pool.execute('SELECT * FROM events WHERE id=?',[id]);return r[0]||null;};
exports.create=async (e,facultyId)=>{const [r]=await pool.execute('INSERT INTO events(title,description,category,event_date,start_time,end_time,venue,capacity,fee,registration_deadline,rules,faculty_id) VALUES(?,?,?,?,?,?,?,?,?,?,?,?)',[e.title,e.description,e.category,e.event_date,e.start_time,e.end_time,e.venue,e.capacity,e.fee||0,e.registration_deadline,e.rules||null,facultyId]);return r.insertId;};
exports.approve=async(id,status)=>{const [r]=await pool.execute('UPDATE events SET status=? WHERE id=?',[status,id]);return r.affectedRows;};
exports.activeCount=async id=>{const [r]=await pool.execute("SELECT COUNT(*) n FROM registrations WHERE event_id=? AND status='registered'",[id]);return r[0].n;};
exports.register=async(student,event)=>pool.execute("INSERT INTO registrations(student_id,event_id,status) VALUES(?,?,'registered') ON DUPLICATE KEY UPDATE status='registered',registered_at=CURRENT_TIMESTAMP",[student,event]);
exports.cancel=async(student,event)=>{const [r]=await pool.execute("UPDATE registrations SET status='cancelled' WHERE student_id=? AND event_id=? AND status='registered'",[student,event]);return r.affectedRows;};
exports.registrations=async id=>{const [r]=await pool.execute('SELECT u.name,u.email,r.status,r.registered_at FROM registrations r JOIN users u ON u.id=r.student_id WHERE r.event_id=?',[id]);return r;};
