-- AFSTORE | PRODUCTOS DE PRUEBA PARA CONECTAR FAVORITOS, CARRITO Y VALORACIONES
-- Ejecuta este archivo DESPUÉS del SQL inicial que crea public.products.

INSERT INTO public.products
  (id, name, slug, description, category, price, image_url, is_published, is_demo)
VALUES
  (
    '00000000-0000-4000-8000-000000000001',
    'Auriculares inalámbricos',
    'auriculares-inalambricos-demo',
    'Ficha de muestra para comprobar el catálogo y los favoritos.',
    'Audio',
    NULL,
    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=700&q=80',
    TRUE,
    TRUE
  ),
  (
    '00000000-0000-4000-8000-000000000002',
    'Reloj inteligente',
    'reloj-inteligente-demo',
    'Ficha de muestra para comprobar el catálogo y los favoritos.',
    'Accesorios',
    NULL,
    'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=700&q=80',
    TRUE,
    TRUE
  ),
  (
    '00000000-0000-4000-8000-000000000003',
    'Teclado para ordenador',
    'teclado-ordenador-demo',
    'Ficha de muestra para comprobar el catálogo y los favoritos.',
    'Informática',
    NULL,
    'https://images.unsplash.com/photo-1587829741301-dc798b83add3?auto=format&fit=crop&w=700&q=80',
    TRUE,
    TRUE
  ),
  (
    '00000000-0000-4000-8000-000000000004',
    'Altavoz portátil',
    'altavoz-portatil-demo',
    'Ficha de muestra para comprobar el catálogo y los favoritos.',
    'Audio',
    NULL,
    'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?auto=format&fit=crop&w=700&q=80',
    TRUE,
    TRUE
  ),
  (
    '00000000-0000-4000-8000-000000000005',
    'AF Phone X1',
    'af-phone-x1-demo',
    'Producto ficticio para probar el carrito y las valoraciones. No está a la venta.',
    'Móviles',
    299.00,
    'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=700&q=80',
    TRUE,
    TRUE
  )
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  slug = EXCLUDED.slug,
  description = EXCLUDED.description,
  category = EXCLUDED.category,
  price = EXCLUDED.price,
  image_url = EXCLUDED.image_url,
  is_published = EXCLUDED.is_published,
  is_demo = EXCLUDED.is_demo,
  updated_at = NOW();
