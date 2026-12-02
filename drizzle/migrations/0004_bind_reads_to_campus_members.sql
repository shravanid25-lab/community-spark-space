CREATE OR REPLACE FUNCTION public.is_campus_member(_user_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT auth.uid() IS NOT NULL
     AND _user_id = auth.uid()
     AND lower(split_part(coalesce(auth.jwt() ->> 'email', ''), '@', 2)) = 'pcu.edu.in'
     AND EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = _user_id)
$$;
REVOKE EXECUTE ON FUNCTION public.is_campus_member(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_campus_member(uuid) TO authenticated;

DROP POLICY IF EXISTS "notes_select_auth" ON public.notes;
CREATE POLICY "notes_select_auth" ON public.notes FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "mp_select_auth" ON public.marketplace_items;
CREATE POLICY "mp_select_auth" ON public.marketplace_items FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "ann_select_auth" ON public.announcements;
CREATE POLICY "ann_select_auth" ON public.announcements FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "events_select_auth" ON public.events;
CREATE POLICY "events_select_auth" ON public.events FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "po_select_auth" ON public.poll_options;
CREATE POLICY "po_select_auth" ON public.poll_options FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "lf_select_auth" ON public.lost_found_items;
CREATE POLICY "lf_select_auth" ON public.lost_found_items FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "clubs_select_auth" ON public.clubs;
CREATE POLICY "clubs_select_auth" ON public.clubs FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));
DROP POLICY IF EXISTS "polls_select_auth" ON public.polls;
CREATE POLICY "polls_select_auth" ON public.polls FOR SELECT TO authenticated
  USING (public.is_campus_member(auth.uid()));

DROP POLICY IF EXISTS "campus_uploads_read_avatars" ON storage.objects;
CREATE POLICY "campus_uploads_read_avatars" ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'campus-uploads'
    AND public.is_campus_member(auth.uid())
    AND EXISTS (SELECT 1 FROM public.profiles p WHERE p.avatar_url = objects.name));

DROP POLICY IF EXISTS "campus_uploads_read_scoped" ON storage.objects;
CREATE POLICY "campus_uploads_read_scoped" ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'campus-uploads' AND (
    (storage.foldername(name))[1] = (auth.uid())::text
    OR (public.is_campus_member(auth.uid()) AND (
      EXISTS (SELECT 1 FROM public.notes n WHERE n.file_path = objects.name)
      OR EXISTS (SELECT 1 FROM public.marketplace_items m WHERE m.image_path = objects.name)
      OR EXISTS (SELECT 1 FROM public.lost_found_items l WHERE l.image_path = objects.name)
      OR EXISTS (SELECT 1 FROM public.clubs c WHERE c.banner_path = objects.name)
    ))
  ));
