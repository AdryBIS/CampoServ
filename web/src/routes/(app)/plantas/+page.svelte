<script lang="ts">
	import type { PageProps } from './$types';
	let { data }: PageProps = $props();
</script>

<div class="mb-6 flex flex-wrap items-end justify-between gap-3">
	<div>
		<h1 class="text-2xl font-bold text-[var(--brand)]">Plantas</h1>
		<p class="text-sm text-slate-600">Ubicación y geocerca de 150 m para validar llegadas.</p>
	</div>
	<a class="btn-primary" href="/plantas/nueva">+ Nueva planta</a>
</div>

<div class="grid gap-3">
	{#each data.plantas as p}
		<a
			class="card-panel block no-underline transition hover:border-[var(--brand-2)]"
			href={`/plantas/${p.id}`}
		>
			<div class="flex flex-wrap items-start justify-between gap-2">
				<div>
					<h2 class="font-semibold text-slate-900">{p.nombre}</h2>
					<p class="text-sm text-slate-600">{p.cliente}</p>
					<p class="mt-1 text-sm text-slate-500">{p.direccion}</p>
				</div>
				<span class="text-xs text-slate-500"
					>{p.latitud.toFixed(5)}, {p.longitud.toFixed(5)}</span
				>
			</div>
		</a>
	{:else}
		<p class="card-panel text-slate-500">No hay plantas. Da de alta la primera.</p>
	{/each}
</div>
