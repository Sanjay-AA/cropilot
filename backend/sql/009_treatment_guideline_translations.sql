-- Curated translations for treatment_guidelines (numbers, units, and product names must stay exact)
CREATE TABLE IF NOT EXISTS public.treatment_guideline_translations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  guideline_id UUID NOT NULL REFERENCES public.treatment_guidelines(id) ON DELETE CASCADE,
  lang TEXT NOT NULL CHECK (lang IN ('ta', 'hi')),
  product_or_method TEXT NOT NULL,
  usage_amount_text TEXT NOT NULL,
  application_frequency TEXT NOT NULL,
  safety_notes TEXT NOT NULL DEFAULT '',
  translated_by TEXT,
  review_status TEXT NOT NULL DEFAULT 'pending_review'
    CHECK (review_status IN ('pending_review', 'reviewed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (guideline_id, lang)
);

ALTER TABLE public.treatment_guideline_translations ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "treatment_guideline_translations_read"
  ON public.treatment_guideline_translations;
CREATE POLICY "treatment_guideline_translations_read"
  ON public.treatment_guideline_translations
  FOR SELECT
  TO authenticated
  USING (true);
