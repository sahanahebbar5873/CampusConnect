// General-purpose module: forwards rejected async controller promises to Express.
module.exports = fn => (req,res,next) => Promise.resolve(fn(req,res,next)).catch(next);
