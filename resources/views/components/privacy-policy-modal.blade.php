@props([
    'id' => 'privacyPolicyModal',
])

@php
    $sections = [
        [
            'badge' => '01',
            'title' => 'Data Pribadi yang Dikumpulkan',
            'body' => 'Sistem hanya mengumpulkan data yang dibutuhkan untuk seleksi PMB Microcredential Polibatam: alamat email aktif, biodata diri (NIK, nama lengkap, TTL, alamat, asal sekolah), berkas persyaratan (KTP, KK, Ijazah/SKL), serta bukti transfer biaya pendaftaran Bank BNI.',
        ],
        [
            'badge' => '02',
            'title' => 'Keamanan & Enkripsi Arsip',
            'body' => 'Kata sandi akun disimpan menggunakan hashing satu arah (bcrypt), data NIK dilindungi pada kolom terenkripsi, dan seluruh aktivitas verifikasi tercatat secara otomatis di log audit sistem (audit logs) untuk mencegah penyalahgunaan.',
        ],
        [
            'badge' => '03',
            'title' => 'Pembatasan Hak Akses (RBAC)',
            'body' => 'Data Anda hanya dapat diakses oleh petugas resmi Polibatam sesuai perannya: Admin Akademik untuk verifikasi berkas, Staf Keuangan untuk validasi bukti pembayaran, serta Super Admin untuk tata kelola sistem. Pendaftar lain tidak dapat melihat data Anda.',
        ],
        [
            'badge' => '04',
            'title' => 'Penggunaan & Hak Pendaftar',
            'body' => 'Arsip pendaftar digunakan semata-mata untuk proses penerimaan mahasiswa baru Politeknik Negeri Batam dan tidak dibagikan kepada pihak ketiga. Anda berhak memperbarui biodata sebelum penguncian final atau menghubungi Helpdesk PMB terkait koreksi data.',
        ],
    ];
@endphp

<div
    id="{{ $id }}"
    class="fixed inset-0 z-50 hidden items-end sm:items-center justify-center bg-slate-900/45 backdrop-blur-xs sm:p-4"
    onclick="if (event.target === this) { this.classList.add('hidden'); this.classList.remove('flex'); }"
>
    <div class="w-full max-w-[430px] max-h-[90vh] overflow-y-auto rounded-t-[28px] sm:rounded-[28px] bg-white shadow-2xl border border-[#E6EEFA]">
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
                            Kebijakan Privasi Data
                        </h2>
                    </div>
                    <p class="mt-1 text-[12px] text-[#64748B] leading-snug">
                        Perlindungan &amp; keamanan arsip calon mahasiswa Politeknik Negeri Batam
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

            <!-- Info Banner -->
            <div class="rounded-[18px] border border-[#D7E6FF] bg-gradient-to-br from-[#F2F7FF] to-[#EBF3FF] p-3.5 flex items-start gap-2.5">
                <svg class="w-5 h-5 text-[#0052CC] shrink-0 mt-0.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
                    <path d="m9 12 2 2 4-4" />
                </svg>
                <p class="text-[11.5px] leading-relaxed text-[#334155] font-medium">
                    Seluruh data pendaftar dikelola sesuai standar keamanan informasi Politeknik Negeri Batam dan prinsip Perlindungan Data Pribadi (UU PDP).
                </p>
            </div>

            <!-- Policy Sections -->
            <div class="space-y-2.5">
                @foreach ($sections as $section)
                    <div class="rounded-2xl bg-white border border-[#E2E8F0] p-3.5 space-y-1.5">
                        <div class="flex items-center gap-2">
                            <span class="rounded-md bg-[#E8F0FE] px-1.5 py-0.5 text-[10.5px] font-extrabold text-[#003BA5]">
                                {{ $section['badge'] }}
                            </span>
                            <h3 class="text-[13px] font-extrabold text-[#0F172A]">
                                {{ $section['title'] }}
                            </h3>
                        </div>
                        <p class="text-[11.5px] leading-relaxed text-[#475569]">
                            {{ $section['body'] }}
                        </p>
                    </div>
                @endforeach
            </div>

            <!-- Close Button -->
            <button
                type="button"
                onclick="document.getElementById('{{ $id }}').classList.add('hidden'); document.getElementById('{{ $id }}').classList.remove('flex');"
                class="w-full rounded-xl bg-[#0052CC] hover:bg-[#003E9C] py-3 text-[13px] font-extrabold text-white transition cursor-pointer"
            >
                Saya Mengerti
            </button>
        </div>
    </div>
</div>
