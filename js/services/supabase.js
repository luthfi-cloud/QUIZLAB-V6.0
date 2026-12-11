// Client configuration uses a public anon/publishable key only. Never add a service_role/secret key here.
export const SUPABASE_CONFIG={url:'',anonKey:''};
export async function connectSupabase(){if(!SUPABASE_CONFIG.url||!SUPABASE_CONFIG.anonKey)return {connected:false,reason:'Supabase belum dikonfigurasi.'};return {connected:false,reason:'Hubungkan client Supabase dan terapkan schema + RLS terlebih dahulu.'};}
