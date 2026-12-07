DROP POLICY IF EXISTS "Users can update their car photos" ON storage.objects;
DROP POLICY IF EXISTS "Users can delete their car photos" ON storage.objects;

CREATE POLICY "Users can update their car photos" ON storage.objects
FOR UPDATE TO authenticated
USING (
  bucket_id = 'car-photos' AND (
    owner_id = (select auth.uid()::text)
    OR EXISTS (
      SELECT 1 FROM public.cars c
      WHERE public.user_belongs_to_company(c.company_id)
        AND c.id::text IN ((storage.foldername(name))[1], (storage.foldername(name))[2])
    )
  )
)
WITH CHECK (bucket_id = 'car-photos');

CREATE POLICY "Users can delete their car photos" ON storage.objects
FOR DELETE TO authenticated
USING (
  bucket_id = 'car-photos' AND (
    owner_id = (select auth.uid()::text)
    OR EXISTS (
      SELECT 1 FROM public.cars c
      WHERE public.user_belongs_to_company(c.company_id)
        AND c.id::text IN ((storage.foldername(name))[1], (storage.foldername(name))[2])
    )
  )
);