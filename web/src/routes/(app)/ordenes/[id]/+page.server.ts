import { error } from '@sveltejs/kit';
import { SUPABASE_URL } from '$app/env/public';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params, locals }) => {
	const { data, error: err } = await locals.supabase
		.from('ordenes')
		.select(
			`
			*,
			plantas (*),
			perfiles:tecnico_id ( id, nombre, correo ),
			evidencias ( id, etiqueta, storage_path, created_at )
		`
		)
		.eq('id', params.id)
		.single();

	if (err || !data) error(404, 'Orden no encontrada');

	const evidencias = (data.evidencias ?? []).map(
		(e: { id: string; etiqueta: string; storage_path: string; created_at: string }) => ({
			...e,
			url: `${SUPABASE_URL}/storage/v1/object/public/evidencias/${e.storage_path}`
		})
	);

	return { orden: { ...data, evidencias } };
};
