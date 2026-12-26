-- =====================================================================
-- KasirPintar POS - Fungsi RPC delete_sale (Hapus Transaksi Permanen)
-- =====================================================================
-- Cara pasang:
-- 1. Buka Supabase Dashboard -> SQL Editor -> New query
-- 2. Tempel seluruh isi file ini lalu klik Run
--
-- Yang dilakukan fungsi ini (hanya untuk role 'admin'):
-- - Memastikan pemanggil login dan merupakan admin toko p_store
-- - Jika transaksi BELUM dibatalkan: mengembalikan stok barang yang
--   belum diretur ke tabel products dan mencatatnya di stock_history
-- - Menghapus data piutang (debts kind='piutang') & debt_payments terkait
-- - Menghapus arus kas (cashflows) yang merujuk ke ID transaksi,
--   no_nota, atau ID piutang terkait
-- - Menghapus data retur penjualan (sale_returns) bila tabelnya ada
-- - Menghapus item transaksi (sale_items) dan transaksi (sales)
-- =====================================================================

CREATE OR REPLACE FUNCTION public.delete_sale(p_store uuid, p_sale uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_sale record;
  v_item record;
  v_debt record;
  v_qty integer;
  v_no_nota text;
  v_restored integer := 0;
  v_deleted_cf integer := 0;
  v_deleted_debts integer := 0;
  v_cf_rows integer := 0;
  v_has_no_nota boolean := false;
BEGIN
  -- 1. Cek autentikasi & hak akses admin pada toko terkait
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Silakan login terlebih dahulu.';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.members
    WHERE store_id = p_store
      AND user_id = auth.uid()
      AND role = 'admin'
  ) THEN
    RAISE EXCEPTION 'Hanya admin yang boleh menghapus transaksi.';
  END IF;

  -- 2. Kunci & ambil data transaksi
  SELECT *
  INTO v_sale
  FROM public.sales
  WHERE id = p_sale
    AND store_id = p_store
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Transaksi tidak ditemukan.';
  END IF;

  -- Ambil no_nota secara aman (jika kolom ada)
  SELECT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'sales'
      AND column_name = 'no_nota'
  ) INTO v_has_no_nota;

  IF v_has_no_nota THEN
    EXECUTE 'SELECT NULLIF(BTRIM(no_nota::text), '''') FROM public.sales WHERE id = $1 AND store_id = $2'
      INTO v_no_nota
      USING p_sale, p_store;
  END IF;

  -- 3. Jika transaksi belum dibatalkan, kembalikan sisa stok yang belum diretur
  IF NOT COALESCE(v_sale.voided, false) THEN
    FOR v_item IN
      SELECT product_id, qty, returned, unit_size
      FROM public.sale_items
      WHERE sale_id = p_sale
    LOOP
      v_qty := GREATEST(0, COALESCE(v_item.qty, 0) - COALESCE(v_item.returned, 0))
               * GREATEST(1, COALESCE(v_item.unit_size, 1));

      IF v_qty > 0 AND v_item.product_id IS NOT NULL THEN
        UPDATE public.products
        SET stock = stock + v_qty
        WHERE id = v_item.product_id
          AND store_id = p_store;

        IF FOUND THEN
          INSERT INTO public.stock_history (store_id, product_id, qty, note)
          VALUES (p_store, v_item.product_id, v_qty, 'Hapus ' || p_sale::text);
          v_restored := v_restored + v_qty;
        END IF;
      END IF;
    END LOOP;
  END IF;

  -- 4. Hapus piutang, riwayat pembayarannya, serta arus kas yang merujuk ke ID piutang
  FOR v_debt IN
    SELECT id
    FROM public.debts
    WHERE store_id = p_store
      AND kind = 'piutang'
      AND ref_id::text = p_sale::text
  LOOP
    DELETE FROM public.cashflows
    WHERE store_id = p_store
      AND note ILIKE '%' || v_debt.id::text || '%';
    GET DIAGNOSTICS v_cf_rows = ROW_COUNT;
    v_deleted_cf := v_deleted_cf + v_cf_rows;

    DELETE FROM public.debt_payments
    WHERE debt_id = v_debt.id;

    DELETE FROM public.debts
    WHERE id = v_debt.id
      AND store_id = p_store;
    v_deleted_debts := v_deleted_debts + 1;
  END LOOP;

  -- 5. Hapus arus kas yang merujuk ke ID transaksi atau no_nota
  -- Catatan: jika RPC lama (create_sale / void_sale / return_items) menulis
  -- format catatan yang berbeda (mis. hanya 8 karakter pertama UUID), sesuaikan
  -- klausa WHERE di bawah agar arus kas ikut terhapus bersih.
  DELETE FROM public.cashflows
  WHERE store_id = p_store
    AND (
      note ILIKE '%' || p_sale::text || '%'
      OR (v_no_nota IS NOT NULL AND note ILIKE '%' || v_no_nota || '%')
    );
  GET DIAGNOSTICS v_cf_rows = ROW_COUNT;
  v_deleted_cf := v_deleted_cf + v_cf_rows;

  -- 6. Hapus retur penjualan (opsional, jika tabel sale_returns tersedia)
  IF to_regclass('public.sale_returns') IS NOT NULL THEN
    EXECUTE 'DELETE FROM public.sale_returns WHERE store_id = $1 AND sale_id = $2'
      USING p_store, p_sale;
  END IF;

  -- 7. Hapus detail item & transaksi utama
  DELETE FROM public.sale_items
  WHERE sale_id = p_sale;

  DELETE FROM public.sales
  WHERE id = p_sale
    AND store_id = p_store;

  RETURN jsonb_build_object(
    'deleted_sale_id', p_sale,
    'was_voided', COALESCE(v_sale.voided, false),
    'restored_qty', v_restored,
    'deleted_cashflows', v_deleted_cf,
    'deleted_debts', v_deleted_debts
  );
END;
$$;

REVOKE ALL ON FUNCTION public.delete_sale(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.delete_sale(uuid, uuid) TO authenticated;
