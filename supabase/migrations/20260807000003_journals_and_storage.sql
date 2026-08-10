-- Migration for journals table
create table if not exists public.journals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  log_date text not null,
  emotion text default 'happy',
  title text not null,
  description text,
  photo_urls text[],
  voice_note_url text,
  tags text[],
  weather text,
  location text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- RLS for journals
alter table public.journals enable row level security;
create policy "Users can view own journals" on public.journals for select using (auth.uid() = user_id);
create policy "Users can insert own journals" on public.journals for insert with check (auth.uid() = user_id);
create policy "Users can update own journals" on public.journals for update using (auth.uid() = user_id);
create policy "Users can delete own journals" on public.journals for delete using (auth.uid() = user_id);

-- Migration for lab_report file_url column
alter table public.lab_report add column if not exists file_url text;

-- Migration for storage buckets
insert into storage.buckets (id, name, public) 
values ('lab-report-pdf', 'lab-report-pdf', true)
on conflict (id) do nothing;

insert into storage.buckets (id, name, public) 
values ('article-images', 'article-images', true)
on conflict (id) do nothing;

-- Policies for lab-report-pdf
create policy "Users can upload their own files" on storage.objects for insert with check ( bucket_id = 'lab-report-pdf' and auth.uid()::text = (storage.foldername(name))[1] );
create policy "Users can view their own files" on storage.objects for select using ( bucket_id = 'lab-report-pdf' );
create policy "Public can view user files if bucket is public" on storage.objects for select using ( bucket_id = 'lab-report-pdf' );
create policy "Users can update their own files" on storage.objects for update using ( bucket_id = 'lab-report-pdf' and auth.uid()::text = (storage.foldername(name))[1] );
create policy "Users can delete their own files" on storage.objects for delete using ( bucket_id = 'lab-report-pdf' and auth.uid()::text = (storage.foldername(name))[1] );

-- Policies for article-images (Admin uploads)
create policy "Public can view article images" on storage.objects for select using ( bucket_id = 'article-images' );
-- Allow authenticated users to upload to article-images (can restrict to admin role if needed)
create policy "Authenticated users can upload article images" on storage.objects for insert with check ( bucket_id = 'article-images' and auth.role() = 'authenticated' );
