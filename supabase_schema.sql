-- =========================================================================
-- TREE SURVIVAL & MONITORING SYSTEM - SUPABASE DATABASE SETUP SCRIPT
-- Copy and paste this entire script into your Supabase Dashboard -> SQL Editor
-- =========================================================================

-- 1. Create 'trees' table
CREATE TABLE IF NOT EXISTS public.trees (
    id TEXT PRIMARY KEY,
    species TEXT NOT NULL,
    caretaker_name TEXT NOT NULL,
    plantation_date DATE NOT NULL,
    location_name TEXT NOT NULL,
    latitude NUMERIC(10, 6),
    longitude NUMERIC(10, 6),
    health_status TEXT DEFAULT 'Healthy',
    soil_moisture NUMERIC(5, 2) DEFAULT 60.00,
    water_level NUMERIC(5, 2) DEFAULT 70.00,
    temperature NUMERIC(5, 2) DEFAULT 28.50,
    humidity NUMERIC(5, 2) DEFAULT 62.00,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    last_updated TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 2. Create 'sensor_logs' table for real-time telemetry streaming
CREATE TABLE IF NOT EXISTS public.sensor_logs (
    id BIGSERIAL PRIMARY KEY,
    tree_id TEXT REFERENCES public.trees(id) ON DELETE CASCADE,
    soil_moisture NUMERIC(5, 2) NOT NULL,
    water_level NUMERIC(5, 2) NOT NULL,
    temperature NUMERIC(5, 2),
    humidity NUMERIC(5, 2),
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 3. Create 'alerts' table for water & health notification logging
CREATE TABLE IF NOT EXISTS public.alerts (
    id BIGSERIAL PRIMARY KEY,
    tree_id TEXT REFERENCES public.trees(id) ON DELETE CASCADE,
    type TEXT NOT NULL, -- 'overwater' or 'low_water'
    message TEXT NOT NULL,
    severity TEXT NOT NULL, -- 'warning' or 'critical'
    read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- 4. Enable Row Level Security (RLS) & Define Public Access Policies
ALTER TABLE public.trees ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sensor_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.alerts ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if re-running
DROP POLICY IF EXISTS "Allow public read access to trees" ON public.trees;
DROP POLICY IF EXISTS "Allow public insert to trees" ON public.trees;
DROP POLICY IF EXISTS "Allow public update to trees" ON public.trees;

DROP POLICY IF EXISTS "Allow public read sensor_logs" ON public.sensor_logs;
DROP POLICY IF EXISTS "Allow public insert sensor_logs" ON public.sensor_logs;

DROP POLICY IF EXISTS "Allow public read alerts" ON public.alerts;
DROP POLICY IF EXISTS "Allow public insert alerts" ON public.alerts;

-- Create policies
CREATE POLICY "Allow public read access to trees" ON public.trees FOR SELECT USING (true);
CREATE POLICY "Allow public insert to trees" ON public.trees FOR INSERT WITH CHECK (true);
CREATE POLICY "Allow public update to trees" ON public.trees FOR UPDATE USING (true);

CREATE POLICY "Allow public read sensor_logs" ON public.sensor_logs FOR SELECT USING (true);
CREATE POLICY "Allow public insert sensor_logs" ON public.sensor_logs FOR INSERT WITH CHECK (true);

CREATE POLICY "Allow public read alerts" ON public.alerts FOR SELECT USING (true);
CREATE POLICY "Allow public insert alerts" ON public.alerts FOR INSERT WITH CHECK (true);

-- 5. Enable Realtime Subscriptions
ALTER PUBLICATION supabase_realtime ADD TABLE public.trees;
ALTER PUBLICATION supabase_realtime ADD TABLE public.sensor_logs;
ALTER PUBLICATION supabase_realtime ADD TABLE public.alerts;

-- 6. Seed Initial Plantation Data for India Tree Survival Monitoring
INSERT INTO public.trees (id, species, caretaker_name, plantation_date, location_name, latitude, longitude, health_status, soil_moisture, water_level, temperature, humidity)
VALUES
('TREE-001', 'Azadirachta indica (Neem)', 'Ramesh Sharma', '2025-06-15', 'Pune Urban Forest Project, MH', 18.520400, 73.856700, 'Healthy', 68.00, 74.00, 28.50, 62.00),
('TREE-002', 'Ficus benghalensis (Banyan)', 'Priya Patel', '2025-07-02', 'Jaipur Greenbelt Drive, RJ', 26.912400, 75.787300, 'Needs Attention', 24.00, 28.00, 34.20, 45.00),
('TREE-003', 'Ficus religiosa (Peepal)', 'Anil Verma', '2025-08-10', 'Varanasi Riverbank Restoration, UP', 25.317600, 82.973900, 'Critical', 14.00, 12.00, 36.80, 38.00),
('TREE-004', 'Mangifera indica (Mango)', 'Sunita Rao', '2025-05-20', 'Bengaluru Eco-Corridor, KA', 12.971600, 77.594600, 'Needs Attention', 89.00, 94.00, 26.10, 79.00),
('TREE-005', 'Tectona grandis (Teak)', 'Rajesh Kumar', '2025-09-01', 'Nagpur Vidarbha Plantation, MH', 21.145800, 79.088200, 'Healthy', 55.00, 65.00, 30.00, 58.00),
('TREE-006', 'Delonix regia (Gulmohar)', 'Meera Sen', '2025-07-24', 'Kolkata Wetland Plantation, WB', 22.572600, 88.363900, 'Healthy', 48.00, 60.00, 29.40, 71.00),
('TREE-007', 'Phyllanthus emblica (Amala)', 'Vikram Singh', '2025-08-18', 'Dehradun Valley Conservation, UK', 30.316500, 78.032200, 'Critical', 18.00, 10.00, 31.50, 50.00),
('TREE-008', 'Shorea robusta (Sal Tree)', 'Kavita Das', '2025-06-30', 'Ranchi Eco Drive, JH', 23.344100, 85.309600, 'Healthy', 62.00, 70.00, 27.80, 64.00)
ON CONFLICT (id) DO UPDATE SET
  soil_moisture = EXCLUDED.soil_moisture,
  water_level = EXCLUDED.water_level,
  health_status = EXCLUDED.health_status;

-- 7. Seed Initial Critical Alert Logs
INSERT INTO public.alerts (tree_id, type, message, severity, read)
VALUES
('TREE-003', 'low_water', '🚨 Alert: TREE-003 (Peepal) water level critical! Immediate watering needed.', 'critical', false),
('TREE-004', 'overwater', '⚠️ Warning: TREE-004 (Mango) is over-watered! Stop irrigation.', 'warning', false),
('TREE-007', 'low_water', '🚨 Alert: TREE-007 (Amala) water level critical! Soil moisture is 18%.', 'critical', true);
