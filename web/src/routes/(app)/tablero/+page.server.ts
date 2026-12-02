import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { data: ordenes, error } = await locals.supabase
		.from('ordenes')
		.select(
			`
			*,
			plantas ( id, nombre, cliente ),
			perfiles:tecnico_id ( id, nombre, correo )
		`
		)
		.order('created_at', { ascending: false });

	if (error) {
		console.error(error);
	}

	return { ordenes: ordenes ?? [] };
};
