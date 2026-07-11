-- Run this script in your Supabase SQL Editor to update the doctor_appointments table

ALTER TABLE public.doctor_appointments
ADD COLUMN doctor_name TEXT,
ADD COLUMN hospital_name TEXT;
