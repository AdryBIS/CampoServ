<script lang="ts">
	import type { PageProps } from './$types';

	let { form, data }: PageProps = $props();
</script>

<main class="mx-auto flex min-h-screen max-w-md flex-col justify-center px-4 py-10">
	<div class="mb-8 text-center">
		<p class="text-sm font-semibold tracking-[0.2em] text-[var(--brand-2)] uppercase">SINSA</p>
		<h1 class="mt-2 text-4xl font-bold tracking-tight text-[var(--brand)]">CampoServ</h1>
		<p class="mt-2 text-slate-600">Panel de coordinación de servicio en campo</p>
	</div>

	<form method="POST" class="card-panel space-y-4">
		{#if data.aviso === 'rol'}
			<p class="rounded-lg bg-amber-50 px-3 py-2 text-sm text-amber-800">
				Tu cuenta no es de coordinador. Usa la app Android.
			</p>
		{/if}
		{#if form?.error}
			<p class="rounded-lg bg-red-50 px-3 py-2 text-sm text-red-700">{form.error}</p>
		{/if}

		<div>
			<label class="label" for="email">Correo</label>
			<input
				class="input"
				id="email"
				name="email"
				type="email"
				required
				autocomplete="username"
				value={form?.email ?? ''}
				placeholder="laura@sinsa.mx"
			/>
		</div>
		<div>
			<label class="label" for="password">Contraseña</label>
			<input
				class="input"
				id="password"
				name="password"
				type="password"
				required
				autocomplete="current-password"
			/>
		</div>
		<button class="btn-primary w-full" type="submit">Entrar al panel</button>
	</form>
</main>
