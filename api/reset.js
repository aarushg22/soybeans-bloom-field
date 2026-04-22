import { createClient } from '@supabase/supabase-js';

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const supabaseUrl = process.env.SUPABASE_URL;
  const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

  if (!supabaseUrl || !supabaseServiceKey) {
    return res.status(500).json({ error: 'Missing Supabase environment variables' });
  }

  const supabase = createClient(supabaseUrl, supabaseServiceKey);

  try {
    // 1. Reset field_state to now
    const { error: fsError } = await supabase
      .from('field_state')
      .update({ started_at: new Date().toISOString() })
      .eq('id', 1);

    if (fsError) throw fsError;

    // 2. Clear all tended flowers
    const { error: tfError } = await supabase
      .from('tended_flowers')
      .delete()
      .neq('day_index', -1); // Delete all

    if (tfError) throw tfError;

    return res.status(200).json({ 
      success: true, 
      message: 'Field restarted successfully' 
    });
  } catch (error) {
    console.error('Reset API error:', error);
    return res.status(500).json({ error: error.message });
  }
}
