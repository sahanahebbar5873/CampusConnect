// Reusable, side-effect-free validation functions.
function hasRequired(data, fields){ return fields.every(f => data[f] !== undefined && data[f] !== null && String(data[f]).trim() !== ''); }
function validEmail(email){ return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(String(email||'')); }
module.exports = { hasRequired, validEmail };
