import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
	const { data } = await locals.supabase
		.from('plantas')
		.select('*')
		.order('nombre', { ascending: true });
	return { plantas: data ?? [] };
};
