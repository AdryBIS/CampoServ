<script lang="ts">
	import { goto } from '$app/navigation';
	import { createSupabaseBrowserClient } from '#lib/supabase/client';
	import type { LayoutProps } from './$types';

	let { data, children }: LayoutProps = $props();

	async function salir() {
		const supabase = createSupabaseBrowserClient();
		await supabase.auth.signOut();
		goto('/login');
	}
</script>

<div class="min-h-screen">
	<header class="border-b border-slate-200/80 bg-white/80 backdrop-blur">
		<div class="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-3 px-4 py-3">
			<a href="/tablero" class="flex items-baseline gap-2 no-underline">
				<span class="text-xl font-bold text-[var(--brand)]">CampoServ</span>
				<span class="text-xs font-semibold tracking-wide text-slate-500 uppercase">SINSA</span>
			</a>
			<nav class="flex flex-wrap items-center gap-1 text-sm font-medium">
				<a class="rounded-lg px-3 py-2 text-slate-700 hover:bg-slate-100" href="/tablero">Tablero</a>
				<a class="rounded-lg px-3 py-2 text-slate-700 hover:bg-slate-100" href="/plantas">Plantas</a>
				<a class="rounded-lg px-3 py-2 text-slate-700 hover:bg-slate-100" href="/ordenes/nueva"
					>Nueva orden</a
				>
			</nav>
			<div class="flex items-center gap-3 text-sm">
				<span class="text-slate-600">{data.perfil.nombre}</span>
				<button class="btn-secondary py-1.5" type="button" onclick={salir}>Salir</button>
			</div>
		</div>
	</header>
	<main class="mx-auto max-w-6xl px-4 py-6">
		{@render children()}
	</main>
</div>
