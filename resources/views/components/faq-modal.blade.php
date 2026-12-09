@props([
    'id' => 'helpModal',
    'contactPersons' => collect(),
])

@php
    $primaryCp = $contactPersons->first();
    $waUrl = $primaryCp ? $primaryCp->whatsappUrl() : 'https://wa.me/6281270001111';
@endphp

<div
    id="{{ $id }}"
    class="fixed inset-0 z-50 hidden items-end sm:items-center justify-center bg-slate-900/45 backdrop-blur-xs sm:p-4"
    onclick="if (event.target === this) { this.classList.add('hidden'); this.classList.remove('flex'); }"
>
    <div class="w-full max-w-[430px] max-h-[92vh] overflow-y-auto rounded-t-[28px] sm:rounded-[28px] bg-white shadow-2xl border border-[#E6EEFA]">
        <!-- Top Drag Handle -->
        <div class="pt-3 pb-1 flex justify-center sticky top-0 bg-white z-10">
            <div class="w-10 h-1 rounded-full bg-[#E2E8F0]"></div>
        </div>

        <div class="px-5 pb-5 space-y-4">
            <!-- Header -->
            <div class="flex items-start justify-between gap-3">
                <div>
                    <div class="flex items-center gap-2">
                        <span class="w-2 h-2 rounded-full bg-[#0052CC] shrink-0"></span>
                        <h2 class="text-[18px] font-extrabold text-[#0F172A] leading-tight">
                            Pusat Bantuan &amp; Info
                        </h2>
                    </div>
                    <p class="mt-1 text-[12px] text-[#64748B] leading-snug">
                        Layanan informasi pendaftaran &amp; tanya jawab calon mahasiswa
                    </p>
                </div>
                <button
                    type="button"
                    onclick="document.getElementById('{{ $id }}').classList.add('hidden'); document.getElementById('{{ $id }}').classList.remove('flex');"
                    aria-label="Tutup"
                    class="w-8 h-8 rounded-full bg-[#F1F5F9] hover:bg-[#E2E8F0] text-[#64748B] flex items-center justify-center shrink-0 transition cursor-pointer"
                >
                    <svg class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="18" y1="6" x2="6" y2="18" />
                        <line x1="6" y1="6" x2="18" y2="18" />
                    </svg>
                </button>
            </div>

            <!-- Hero Helpdesk Card -->
            <div class="rounded-[20px] border border-[#D7E6FF] bg-gradient-to-br from-[#F2F7FF] to-[#EBF3FF] p-4 space-y-3.5">
                <div class="flex items-start gap-3">
                    <div class="w-10 h-10 rounded-xl bg-white border border-[#DCE9FF] text-[#0052CC] flex items-center justify-center shrink-0 shadow-2xs">
                        <svg class="w-5 h-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M3 18v-6a9 9 0 0 1 18 0v6" />
                            <path d="M21 19a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3zM3 19a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2H3z" />
                        </svg>
                    </div>
                    <div class="min-w-0">
                        <p class="text-[14px] font-extrabold text-[#0F172A]">Butuh Bantuan Panitia PMB?</p>
                        <p class="text-[11.5px] text-[#475569] leading-relaxed mt-0.5">
                            Tim admisi siap membantu kendala teknis dan administrasi Anda.
                        </p>
                        <div class="mt-2 flex items-center gap-1.5 text-[11px] text-[#475569]">
                            <span class="w-2 h-2 rounded-full bg-[#10B981] shrink-0"></span>
                            <span>Layanan aktif: <strong class="text-[#0F172A]">Senin - Jumat (08.00 - 17.00 WIB)</strong></span>
                        </div>
                    </div>
                </div>

                <a
                    href="{{ $waUrl }}"
                    target="_blank"
                    rel="noopener noreferrer"
                    class="w-full rounded-xl bg-[#16C45A] hover:bg-[#12B04F] py-2.5 px-4 text-[13px] font-extrabold text-white inline-flex items-center justify-center gap-2 shadow-[0_4px_14px_rgba(22,196,90,0.28)] transition"
                >
                    <svg class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M21 11.5a8.38 8.38 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.38 8.38 0 0 1-3.8-.9L3 21l1.9-5.7a8.38 8.38 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.38 8.38 0 0 1 3.8-.9h.5a8.48 8.48 0 0 1 8 8v.5z" />
                    </svg>
                    <span>Chat Helpdesk WhatsApp</span>
                </a>
            </div>

            <!-- FAQ Section Header -->
            <div class="flex items-center justify-between pt-1">
                <div class="flex items-center gap-1.5 text-[11px] font-extrabold tracking-[0.06em] text-[#475569] uppercase">
                    <svg class="w-3.5 h-3.5 text-[#0052CC]" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="10" />
                        <path d="M9.09 9a3 3 0 0 1 5.83 1c0 2-3 3-3 3" />
                        <line x1="12" y1="17" x2="12.01" y2="17" />
                    </svg>
                    <span>PERTANYAAN UMUM (FAQ)</span>
                </div>
                <span class="rounded-full bg-[#F1F5F9] px-2.5 py-0.5 text-[10.5px] font-bold text-[#64748B]">
                    4 Info
                </span>
            </div>

            <!-- FAQ Accordion Items -->
            <div class="space-y-2.5">
                <!-- FAQ 1 (Expanded by default) -->
                <div class="faq-item rounded-2xl border border-[#2563EB] bg-white p-3.5 transition" data-faq-group="{{ $id }}">
                    <button
                        type="button"
                        onclick="toggleFaqItem(this)"
                        class="w-full flex items-center justify-between gap-2 text-left cursor-pointer"
                    >
                        <span class="faq-title text-[13px] font-extrabold text-[#0052CC]">
                            Di mana saya harus mendaftar akun Maba?
                        </span>
                        <svg class="faq-chevron w-4 h-4 text-[#0052CC] shrink-0 rotate-180 transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="6 9 12 15 18 9" />
                        </svg>
                    </button>
                    <div class="faq-body mt-2.5 rounded-xl bg-[#F8FAFF] border border-[#E6EEFA] p-3">
                        <p class="text-[11.5px] text-[#475569] leading-relaxed">
                            Pendaftaran akun baru, pengisian biodata/formulir, unggah berkas persyaratan, hingga unggah bukti pembayaran dilakukan langsung di dalam aplikasi ini melalui menu <strong>Daftar Akun</strong> &amp; <strong>Formulir Pendaftaran</strong>.
                        </p>
                    </div>
                </div>

                <!-- FAQ 2 -->
                <div class="faq-item rounded-2xl border border-[#E2E8F0] bg-white p-3.5 transition" data-faq-group="{{ $id }}">
                    <button
                        type="button"
                        onclick="toggleFaqItem(this)"
                        class="w-full flex items-center justify-between gap-2 text-left cursor-pointer"
                    >
                        <div class="min-w-0">
                            <p class="faq-title text-[13px] font-extrabold text-[#0F172A]">
                                Aplikasi mobile ini digunakan untuk apa?
                            </p>
                            <p class="faq-preview text-[11px] text-[#64748B] truncate mt-0.5">
                                Aplikasi ini digunakan untuk pendaftaran Maba,...
                            </p>
                        </div>
                        <svg class="faq-chevron w-4 h-4 text-[#64748B] shrink-0 transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="6 9 12 15 18 9" />
                        </svg>
                    </button>
                    <div class="faq-body hidden mt-2.5 rounded-xl bg-[#F8FAFC] border border-[#E2E8F0] p-3">
                        <p class="text-[11.5px] text-[#475569] leading-relaxed">
                            Aplikasi ini digunakan untuk pendaftaran calon Maba, pengisian formulir, unggah berkas &amp; bukti transfer, serta memantau status verifikasi secara real-time.
                        </p>
                    </div>
                </div>

                <!-- FAQ 3 -->
                <div class="faq-item rounded-2xl border border-[#E2E8F0] bg-white p-3.5 transition" data-faq-group="{{ $id }}">
                    <button
                        type="button"
                        onclick="toggleFaqItem(this)"
                        class="w-full flex items-center justify-between gap-2 text-left cursor-pointer"
                    >
                        <div class="min-w-0">
                            <p class="faq-title text-[13px] font-extrabold text-[#0F172A]">
                                Berapa biaya pendaftaran &amp; metode bayarnya?
                            </p>
                            <p class="faq-preview text-[11px] text-[#64748B] truncate mt-0.5">
                                Biaya seleksi Rp200.000 melalui transfer Bank BNI...
                            </p>
                        </div>
                        <svg class="faq-chevron w-4 h-4 text-[#64748B] shrink-0 transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="6 9 12 15 18 9" />
                        </svg>
                    </button>
                    <div class="faq-body hidden mt-2.5 rounded-xl bg-[#F8FAFC] border border-[#E2E8F0] p-3">
                        <p class="text-[11.5px] text-[#475569] leading-relaxed">
                            Biaya pendaftaran sebesar Rp200.000 yang dibayarkan melalui transfer rekening Bank BNI resmi Polibatam, lalu bukti transfer diunggah di tahap 3 formulir.
                        </p>
                    </div>
                </div>

                <!-- FAQ 4 -->
                <div class="faq-item rounded-2xl border border-[#E2E8F0] bg-white p-3.5 transition" data-faq-group="{{ $id }}">
                    <button
                        type="button"
                        onclick="toggleFaqItem(this)"
                        class="w-full flex items-center justify-between gap-2 text-left cursor-pointer"
                    >
                        <div class="min-w-0">
                            <p class="faq-title text-[13px] font-extrabold text-[#0F172A]">
                                Bagaimana jika berkas KTP/Ijazah ditolak?
                            </p>
                        </div>
                        <svg class="faq-chevron w-4 h-4 text-[#64748B] shrink-0 transition-transform" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="6 9 12 15 18 9" />
                        </svg>
                    </button>
                    <div class="faq-body hidden mt-2.5 rounded-xl bg-[#F8FAFC] border border-[#E2E8F0] p-3">
                        <p class="text-[11.5px] text-[#475569] leading-relaxed">
                            Jika status berkas Perlu Revisi, silakan baca catatan dari Admin pada menu Status, lalu unggah ulang berkas perbaikan langsung melalui menu Formulir di aplikasi ini.
                        </p>
                    </div>
                </div>
            </div>

            <!-- Sekretariat Panitia PMB Polibatam Card -->
            <div class="rounded-2xl border border-[#E2E8F0] bg-white p-4 space-y-2.5">
                <div class="flex items-center gap-2">
                    <span class="w-2 h-2 rounded-full bg-[#0052CC] shrink-0"></span>
                    <p class="text-[12.5px] font-extrabold text-[#0F172A]">Sekretariat Panitia PMB Polibatam</p>
                </div>
                <div class="space-y-2 text-[11.5px]">
                    <div class="flex items-start gap-2.5 text-[#475569]">
                        <svg class="w-4 h-4 text-[#0052CC] shrink-0 mt-0.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" />
                            <circle cx="12" cy="10" r="3" />
                        </svg>
                        <div>
                            <p class="font-bold text-[#0F172A]">Gedung Utama Lt. 1 Politeknik Negeri Batam</p>
                            <p class="text-[#64748B]">Jl. Ahmad Yani, Batam Centre, Kota Batam, Kepulauan Riau</p>
                        </div>
                    </div>
                    <div class="flex items-center gap-2.5">
                        <svg class="w-4 h-4 text-[#0052CC] shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <rect x="2" y="4" width="20" height="16" rx="2" />
                            <path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7" />
                        </svg>
                        <span class="font-bold text-[#0052CC]">pmb@polibatam.ac.id</span>
                    </div>
                    <div class="flex items-center gap-2.5">
                        <svg class="w-4 h-4 text-[#0052CC] shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72 12.84 12.84 0 0 0 .7 2.81 2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45 12.84 12.84 0 0 0 2.81.7A2 2 0 0 1 22 16.92z" />
                        </svg>
                        <span class="font-bold text-[#0F172A]">(0778) 469858 <span class="font-normal text-[#64748B]">ext. 1017</span></span>
                    </div>
                </div>
            </div>

            <!-- Close Button -->
            <button
                type="button"
                onclick="document.getElementById('{{ $id }}').classList.add('hidden'); document.getElementById('{{ $id }}').classList.remove('flex');"
                class="w-full rounded-xl bg-[#F1F5F9] hover:bg-[#E2E8F0] py-3 px-4 text-[13px] font-extrabold text-[#0F172A] transition cursor-pointer"
            >
                Mengerti &amp; Tutup Bantuan
            </button>
        </div>
    </div>
</div>

<script>
    if (typeof window.toggleFaqItem !== 'function') {
        window.toggleFaqItem = function (button) {
            const card = button.closest('.faq-item');
            const body = card.querySelector('.faq-body');
            const preview = card.querySelector('.faq-preview');
            const chevron = card.querySelector('.faq-chevron');
            const title = card.querySelector('.faq-title');
            const isHidden = body.classList.contains('hidden');

            if (isHidden) {
                body.classList.remove('hidden');
                if (preview) preview.classList.add('hidden');
                chevron.classList.add('rotate-180', 'text-[#0052CC]');
                chevron.classList.remove('text-[#64748B]');
                card.classList.add('border-[#2563EB]');
                card.classList.remove('border-[#E2E8F0]');
                title.classList.add('text-[#0052CC]');
                title.classList.remove('text-[#0F172A]');
            } else {
                body.classList.add('hidden');
                if (preview) preview.classList.remove('hidden');
                chevron.classList.remove('rotate-180', 'text-[#0052CC]');
                chevron.classList.add('text-[#64748B]');
                card.classList.remove('border-[#2563EB]');
                card.classList.add('border-[#E2E8F0]');
                title.classList.remove('text-[#0052CC]');
                title.classList.add('text-[#0F172A]');
            }
        };
    }
</script>
