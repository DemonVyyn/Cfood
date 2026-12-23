<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\Models\LabUser;

class LabSqlInjectionController extends Controller
{
    // LAB ONLY - sengaja rentan
    public function vulnerableSearch(Request $request)
    {
        $email = $request->query('email');

        $sql = "SELECT id, name, email
                FROM lab_users
                WHERE email = '" . $email . "'";

        return response()->json(DB::select($sql));
    }

    // MITIGASI - menggunakan parameter binding
    public function safeSearch(Request $request)
    {
        $email = $request->query('email');

        $rows = DB::select(
            'SELECT id, name, email
             FROM lab_users
             WHERE email = ?',
            [$email]
        );

        return response()->json($rows);
    }

    // MITIGASI - menggunakan Laravel Query Builder
    public function queryBuilderSearch(Request $request)
    {
    $email = $request->query('email');

    $rows = DB::table('lab_users')
        ->select('id', 'name', 'email')
        ->where('email', $email)
        ->get();

    return response()->json($rows);
    }

    // MITIGASI - menggunakan Laravel Eloquent ORM
    public function eloquentSearch(Request $request)
    {
    $email = $request->query('email');

    $rows = LabUser::query()
        ->where('email', $email)
        ->get(['id', 'name', 'email']);

    return response()->json($rows);
    }
}

