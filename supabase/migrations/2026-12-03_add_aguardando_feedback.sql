-- ============================================================================
-- JobFlow — Migração: nova etapa "Aguardando feedback"
-- Fica entre "Teste técnico" e "Proposta".
-- Execute uma única vez no SQL Editor do Supabase.
-- Seguro para rodar de novo (idempotente) e não altera nenhum dado existente.
-- ============================================================================

BEGIN;

-- Remove a restrição antiga de status, qualquer que seja o nome gerado pelo Postgres
DO $$
DECLARE
  c record;
BEGIN
  FOR c IN
    SELECT con.conname
    FROM pg_constraint con
    JOIN pg_class rel ON rel.oid = con.conrelid
    JOIN pg_namespace nsp ON nsp.oid = rel.relnamespace
    WHERE nsp.nspname = 'public'
      AND rel.relname = 'job_applications'
      AND con.contype = 'c'
      AND pg_get_constraintdef(con.oid) ILIKE '%status%'
  LOOP
    EXECUTE format('ALTER TABLE public.job_applications DROP CONSTRAINT %I', c.conname);
  END LOOP;
END $$;

-- Recria a restrição já com o novo status
ALTER TABLE public.job_applications
  ADD CONSTRAINT job_applications_status_check CHECK (
    status IN (
      'candidatado',
      'em_analise',
      'entrevista',
      'teste_tecnico',
      'aguardando_feedback',
      'proposta',
      'aprovado',
      'reprovado',
      'sem_resposta',
      'desistencia'
    )
  );

COMMIT;

-- Conferência (opcional): deve listar a restrição com 'aguardando_feedback'
-- SELECT conname, pg_get_constraintdef(oid)
-- FROM pg_constraint
-- WHERE conrelid = 'public.job_applications'::regclass AND contype = 'c';

