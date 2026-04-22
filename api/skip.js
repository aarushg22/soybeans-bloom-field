import { createClient } from '@supabase/supabase-js';

const DAY_MS = 12 * 60 * 60 * 1000; // 12 hours as per current config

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
    // 1. Get current state
    const { data: fs, error: fetchError } = await supabase
      .from('field_state')
      .select('started_at')
      .eq('id', 1)
      .single();

    if (fetchError) throw fetchError;

    const startedAt = new Date(fs.started_at).getTime();
    const now = Date.now();
    const elapsed = now - startedAt;
    
    // 2. Calculate how much time is left in the current 12-hour cycle
    const msIntoDay = elapsed % DAY_MS;
    const msRemaining = DAY_MS - msIntoDay;

    // 3. Subtract that remaining time from started_at to "fast forward" to the end of the bloom
    const newStartedAt = new Date(startedAt - msRemaining).toISOString();

    const { error: updateError } = await supabase
      .from('field_state')
      .update({ started_at: newStartedAt })
      .eq('id', 1);

    if (updateError) throw updateError;

    return res.status(200).json({ 
      success: true, 
      message: 'Flower skipped to full bloom',
      new_started_at: newStartedAt 
    });
  } catch (error) {
    console.error('Skip API error:', error);
    return res.status(500).json({ error: error.message });
  }
}
