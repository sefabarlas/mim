package com.sefabarlas.mim

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.os.Build

/** Mim kapalıyken eşitler: internet varsa hemen, yoksa bağlanınca. Olmazsa Android yineler. */
class EsitlemeIsi : JobService() {
    private var motor: ArkaMotor? = null

    override fun onStartJob(is_: JobParameters): Boolean {
        motor = ArkaMotor(applicationContext, ArkaMotor.UYAN) { oldu ->
            motor = null
            jobFinished(is_, oldu != true)
        }
        return true
    }

    override fun onStopJob(is_: JobParameters): Boolean {
        motor?.durdur()
        return true
    }

    companion object {
        private const val NO = 1

        fun kur(context: Context) {
            val is_ = JobInfo.Builder(NO, ComponentName(context, EsitlemeIsi::class.java))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPersisted(true) // Telefon yeniden başlasa da gider.
            val isler = context.getSystemService(JobScheduler::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                is_.setExpedited(true)
                if (isler.schedule(is_.build()) == JobScheduler.RESULT_SUCCESS) return
                // Az açılan uygulamanın hızlı iş hakkı biter; o zaman sırasını bekler.
                is_.setExpedited(false)
            }
            isler.schedule(is_.build())
        }
    }
}
