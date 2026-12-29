const model=require('../models/eventModel');const service=require('../services/eventService');const {hasRequired}=require('../utils/validation');const {ok,fail}=require('../utils/response');
const fields=['title','description','category','event_date','start_time','end_time','venue','capacity','registration_deadline'];
exports.list=async(req,res)=>ok(res,await model.list(req.query.search));
exports.create=async(req,res)=>{if(!hasRequired(req.body,fields))return fail(res,'Complete all required event fields');return ok(res,{id:await service.create(req.body,req.user.id)},'Submitted for admin approval',201);};
exports.approve=async(req,res)=>{if(!['approved','rejected'].includes(req.body.status))return fail(res,'Status must be approved or rejected');if(!await model.find(req.params.id))return fail(res,'Event not found',404);await model.approve(req.params.id,req.body.status);return ok(res,null,`Event ${req.body.status}`);};
exports.register=async(req,res)=>{await service.register(Number(req.params.id),req.user.id);return ok(res,null,'Registration successful',201);};
exports.cancel=async(req,res)=>{if(!await model.cancel(req.user.id,req.params.id))return fail(res,'Active registration not found',404);return ok(res,null,'Registration cancelled');};
exports.participants=async(req,res)=>{const e=await model.find(req.params.id);if(!e)return fail(res,'Event not found',404);if(req.user.role!=='admin'&&e.faculty_id!==req.user.id)return fail(res,'Not allowed',403);return ok(res,await model.registrations(req.params.id));};
