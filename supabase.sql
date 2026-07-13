-- -----------------------------------------------------------------------------
-- Dental Clinic Management System (ERP) - Final Schema
-- Please run this script in the Supabase SQL Editor
-- -----------------------------------------------------------------------------

-- Drop existing tables to start fresh (CAUTION: THIS DELETES ALL DATA)
DROP TABLE IF EXISTS public.inventory_transactions CASCADE;
DROP TABLE IF EXISTS public.inventory_items CASCADE;
DROP TABLE IF EXISTS public.expenses CASCADE;
DROP TABLE IF EXISTS public.payments CASCADE;
DROP TABLE IF EXISTS public.invoice_items CASCADE;
DROP TABLE IF EXISTS public.invoices CASCADE;
DROP TABLE IF EXISTS public.dental_charts_history CASCADE;
DROP TABLE IF EXISTS public.tooth_conditions CASCADE;
DROP TABLE IF EXISTS public.patient_treatments CASCADE;
DROP TABLE IF EXISTS public.treatments_catalog CASCADE;
DROP TABLE IF EXISTS public.appointments CASCADE;
DROP TABLE IF EXISTS public.patient_files CASCADE;
DROP TABLE IF EXISTS public.patient_timeline CASCADE;
DROP TABLE IF EXISTS public.patients CASCADE;
DROP TABLE IF EXISTS public.notifications CASCADE;
DROP TABLE IF EXISTS public.settings CASCADE;

-- -----------------------------------------------------------------------------
-- 1. Patients Module
-- -----------------------------------------------------------------------------
CREATE TABLE public.patients (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_number SERIAL UNIQUE, -- Auto Increment Patient Number
    full_name TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    secondary_phone TEXT,
    email TEXT,
    date_of_birth DATE,
    age INTEGER,
    gender TEXT,
    blood_type TEXT,
    marital_status TEXT,
    address TEXT,
    chronic_diseases TEXT,
    allergies TEXT,
    current_medications TEXT,
    medical_history TEXT,
    notes TEXT,
    photo_url TEXT,
    last_visit DATE
);

CREATE TABLE public.patient_files (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    file_name TEXT NOT NULL,
    file_type TEXT NOT NULL, -- Image, PDF
    file_url TEXT NOT NULL,
    notes TEXT
);

CREATE TABLE public.patient_timeline (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    action_type TEXT NOT NULL, -- Visit, Note, Update, Treatment
    description TEXT NOT NULL
);

-- -----------------------------------------------------------------------------
-- 2. Dental Chart & Treatments
-- -----------------------------------------------------------------------------
CREATE TABLE public.tooth_conditions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    tooth_number INTEGER NOT NULL, -- FDI Notation (11-48)
    condition TEXT DEFAULT 'سليم' NOT NULL, -- سليم، تسوس، حشو...
    UNIQUE(patient_id, tooth_number)
);

CREATE TABLE public.dental_charts_history (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    session_date DATE DEFAULT CURRENT_DATE,
    doctor_diagnosis TEXT,
    treatment_plan TEXT,
    notes TEXT
);

CREATE TABLE public.treatments_catalog (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    cost DECIMAL(10,2) NOT NULL
);

CREATE TABLE public.patient_treatments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    treatment_date TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    treatment_id UUID REFERENCES public.treatments_catalog(id) ON DELETE SET NULL,
    treatment_name TEXT NOT NULL,
    tooth_number INTEGER,
    cost DECIMAL(10,2) NOT NULL,
    doctor_name TEXT,
    status TEXT DEFAULT 'مكتمل' NOT NULL, -- مكتمل, جاري, مؤجل
    notes TEXT
);

-- -----------------------------------------------------------------------------
-- 3. Appointments
-- -----------------------------------------------------------------------------
CREATE TABLE public.appointments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    appointment_date TIMESTAMP WITH TIME ZONE NOT NULL,
    visit_type TEXT,
    doctor_name TEXT,
    notes TEXT,
    status TEXT DEFAULT 'انتظار' NOT NULL -- انتظار, مؤكد, تم, لم يحضر, ملغى
);

-- -----------------------------------------------------------------------------
-- 4. Financial (Invoices, Payments, Expenses)
-- -----------------------------------------------------------------------------
CREATE TABLE public.invoices (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    invoice_number SERIAL UNIQUE,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    issue_date DATE DEFAULT CURRENT_DATE NOT NULL,
    total_amount DECIMAL(10,2) DEFAULT 0 NOT NULL,
    discount DECIMAL(10,2) DEFAULT 0 NOT NULL,
    tax DECIMAL(10,2) DEFAULT 0 NOT NULL,
    net_amount DECIMAL(10,2) DEFAULT 0 NOT NULL,
    paid_amount DECIMAL(10,2) DEFAULT 0 NOT NULL,
    remaining_amount DECIMAL(10,2) DEFAULT 0 NOT NULL,
    status TEXT DEFAULT 'غير مدفوعة' NOT NULL -- مدفوعة, مدفوعة جزئياً, غير مدفوعة, ملغية
);

CREATE TABLE public.invoice_items (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    invoice_id UUID REFERENCES public.invoices(id) ON DELETE CASCADE NOT NULL,
    description TEXT NOT NULL,
    quantity INTEGER DEFAULT 1 NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total DECIMAL(10,2) NOT NULL
);

CREATE TABLE public.payments (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    invoice_id UUID REFERENCES public.invoices(id) ON DELETE CASCADE NOT NULL,
    patient_id UUID REFERENCES public.patients(id) ON DELETE CASCADE NOT NULL,
    payment_date TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method TEXT DEFAULT 'نقدي',
    notes TEXT
);

CREATE TABLE public.expenses (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    expense_date DATE DEFAULT CURRENT_DATE NOT NULL,
    category TEXT NOT NULL, -- إيجار، مرتبات، كهرباء، أخرى...
    amount DECIMAL(10,2) NOT NULL,
    description TEXT,
    notes TEXT,
    receipt_url TEXT
);

-- -----------------------------------------------------------------------------
-- 5. Inventory
-- -----------------------------------------------------------------------------
CREATE TABLE public.inventory_items (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    item_name TEXT NOT NULL,
    item_code TEXT UNIQUE,
    barcode TEXT UNIQUE,
    category TEXT,
    company TEXT,
    unit TEXT,
    quantity INTEGER DEFAULT 0 NOT NULL,
    minimum_stock INTEGER DEFAULT 10 NOT NULL,
    purchase_price DECIMAL(10,2) DEFAULT 0 NOT NULL,
    expiry_date DATE,
    notes TEXT
);

CREATE TABLE public.inventory_transactions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    item_id UUID REFERENCES public.inventory_items(id) ON DELETE CASCADE NOT NULL,
    transaction_type TEXT NOT NULL, -- وارد, منصرف
    quantity INTEGER NOT NULL,
    date TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    notes TEXT
);

-- -----------------------------------------------------------------------------
-- 6. Notifications & Settings
-- -----------------------------------------------------------------------------
CREATE TABLE public.notifications (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL, -- warning, info, error
    is_read BOOLEAN DEFAULT false
);

CREATE TABLE public.settings (
    id INTEGER PRIMARY KEY DEFAULT 1,
    clinic_name TEXT NOT NULL DEFAULT 'عيادتي',
    logo_url TEXT,
    phone TEXT,
    address TEXT,
    city TEXT,
    country TEXT,
    email TEXT,
    currency TEXT DEFAULT 'EGP',
    date_format TEXT DEFAULT 'DD/MM/YYYY',
    time_format TEXT DEFAULT '12h',
    system_language TEXT DEFAULT 'ar',
    theme TEXT DEFAULT 'system'
);
INSERT INTO public.settings (id, clinic_name) VALUES (1, 'عيادتي') ON CONFLICT (id) DO NOTHING;

-- -----------------------------------------------------------------------------
-- 7. Database Triggers (Automations)
-- -----------------------------------------------------------------------------

-- Trigger: Update Invoice Remaining Amount and Status after a Payment
CREATE OR REPLACE FUNCTION update_invoice_after_payment()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE invoices
    SET paid_amount = paid_amount + NEW.amount,
        remaining_amount = net_amount - (paid_amount + NEW.amount),
        status = CASE 
            WHEN (net_amount - (paid_amount + NEW.amount)) <= 0 THEN 'مدفوعة'
            WHEN (paid_amount + NEW.amount) > 0 THEN 'مدفوعة جزئياً'
            ELSE 'غير مدفوعة'
        END
    WHERE id = NEW.invoice_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_invoice_payment
AFTER INSERT ON payments
FOR EACH ROW
EXECUTE FUNCTION update_invoice_after_payment();

-- Trigger: Update Inventory Quantity after Transaction
CREATE OR REPLACE FUNCTION update_inventory_quantity()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.transaction_type = 'وارد' THEN
        UPDATE inventory_items SET quantity = quantity + NEW.quantity WHERE id = NEW.item_id;
    ELSIF NEW.transaction_type = 'منصرف' THEN
        UPDATE inventory_items SET quantity = quantity - NEW.quantity WHERE id = NEW.item_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_inventory
AFTER INSERT ON inventory_transactions
FOR EACH ROW
EXECUTE FUNCTION update_inventory_quantity();


-- -----------------------------------------------------------------------------
-- 8. Row Level Security & Indexes
-- -----------------------------------------------------------------------------
CREATE INDEX idx_patients_name ON public.patients(full_name);
CREATE INDEX idx_appointments_date ON public.appointments(appointment_date);
CREATE INDEX idx_invoices_patient ON public.invoices(patient_id);
CREATE INDEX idx_payments_invoice ON public.payments(invoice_id);

-- Enable RLS and create permissive policies for MVP (Change for production auth)
ALTER TABLE public.patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patient_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patient_timeline ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tooth_conditions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dental_charts_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treatments_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.patient_treatments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoice_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow all" ON public.patients FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.patient_files FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.patient_timeline FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.tooth_conditions FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.dental_charts_history FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.treatments_catalog FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.patient_treatments FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.appointments FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.invoices FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.invoice_items FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.payments FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.expenses FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.inventory_items FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.inventory_transactions FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.notifications FOR ALL USING (true);
CREATE POLICY "Allow all" ON public.settings FOR ALL USING (true);
