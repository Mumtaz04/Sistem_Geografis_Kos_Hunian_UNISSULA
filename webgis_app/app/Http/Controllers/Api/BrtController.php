<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\DB;

class BrtController extends Controller
{
    public function rute()
    {
        $rows = DB::table('rute_brt')
            ->select([
                'id_rute',
                'kode_koridor',
                'nama_trayek',
                'arah_rute',
                'jam_operasional',
                'tarif_mahasiswa',
                DB::raw('ST_AsGeoJSON(ST_Transform(geom, 4326)) as geometry'),
            ])->get();

        $features = $rows->map(fn ($r) => [
            'type' => 'Feature',
            'geometry' => json_decode($r->geometry, true),
            'properties' => [
                'id_rute' => $r->id_rute,
                'kode_koridor' => $r->kode_koridor,
                'nama_trayek' => $r->nama_trayek,
                'arah_rute' => $r->arah_rute,
                'jam_operasional' => $r->jam_operasional,
                'tarif_mahasiswa' => $r->tarif_mahasiswa,
            ],
        ]);

        return response()->json([
            'type' => 'FeatureCollection',
            'features' => $features,
        ]);
    }

    public function halte()
    {
        $rows = DB::table('halte_brt')
            ->select([
                'id_halte',
                'nama_halte',
                'kode_koridor',
                'jenis_halte',
                'akses_kampus',
                'kondisi_fisik',
                DB::raw('ST_AsGeoJSON(ST_Transform(geom, 4326)) as geometry'),
            ])->get();

        $features = $rows->map(fn ($h) => [
            'type' => 'Feature',
            'geometry' => json_decode($h->geometry, true),
            'properties' => [
                'id_halte' => $h->id_halte,
                'nama_halte' => $h->nama_halte,
                'kode_koridor' => $h->kode_koridor,
                'jenis_halte' => $h->jenis_halte,
                'akses_kampus' => $h->akses_kampus,
                'kondisi_fisik' => $h->kondisi_fisik,
            ],
        ]);

        return response()->json([
            'type' => 'FeatureCollection',
            'features' => $features,
        ]);
    }
}