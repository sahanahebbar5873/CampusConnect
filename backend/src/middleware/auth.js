const jwt = require('jsonwebtoken');
const { fail } = require('../utils/response');
function authenticate(req,res,next){
 const h=req.headers.authorization||''; const token=h.startsWith('Bearer ')?h.slice(7):null;
 if(!token) return fail(res,'Login token required',401);
 try{req.user=jwt.verify(token,process.env.JWT_SECRET);next();}catch(e){return fail(res,'Invalid or expired token',401);}
}
function allowRoles(...roles){return (req,res,next)=>roles.includes(req.user?.role)?next():fail(res,'Not authorized',403);}
module.exports={authenticate,allowRoles};
