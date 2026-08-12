//+------------------------------------------------------------------+
//|                                                    SMC_Core.mq5  |
//|                                  Copyright 2026, Smart Systems   |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
property copyright "Copyright 2026"
property link      "https://www.mql5.com"
property version   "1.10"
property indicator_chart_window
property indicator_buffers 2
property indicator_plots   2

//--- plot Highs and Lows
input int SwingStrength = 3; // قوة التأرجح (عدد الشموع يميناً ويساراً)

//--- buffers
double HighBuffer[];
double LowBuffer[];

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
{
   // ربط المصفوفات بالرسومات البيانية
   SetIndexBuffer(0, HighBuffer, INDICATOR_DATA);
   SetIndexBuffer(1, LowBuffer, INDICATOR_DATA);
   
   // تخصيص الأشكال على الشارت
   PlotIndexSetString(0, PLOT_LABEL, "Swing High");
   PlotIndexSetInteger(0, PLOT_TYPE, DRAW_ARROW);
   PlotIndexSetInteger(0, PLOT_ARROW, 233); // سهم لأعلى
   
   PlotIndexSetString(1, PLOT_LABEL, "Swing Low");
   PlotIndexSetInteger(1, PLOT_TYPE, DRAW_ARROW);
   PlotIndexSetInteger(1, PLOT_ARROW, 234); // سهم لأسفل
   
   // قلب المصفوفات لتتناسب مع ترتيب السلاسل الزمنية (من الأحدث للأقدم)
   ArraySetAsSeries(HighBuffer, true);
   ArraySetAsSeries(LowBuffer, true);

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const long &spread[])
{
   // التأكد من وجود بيانات كافية للتحليل
   if(rates_total < SwingStrength * 2 + 1) return(0);

   // قلب مصفوفات السعر لتتوافق مع المخرجات
   ArraySetAsSeries(high, true);
   ArraySetAsSeries(low, true);

   // حساب نقطة البداية للمسح
   int limit = rates_total - prev_calculated;
   
   // إذا كان المؤشر يعمل لأول مرة أو يحتاج لإعادة حساب
   if(limit > 1) 
   {
      limit = rates_total - SwingStrength - 1;
      // تفريغ المصفوفات
      ArrayInitialize(HighBuffer, EMPTY_VALUE);
      ArrayInitialize(LowBuffer, EMPTY_VALUE);
   }
   
   // لا تفحص الشموع التي لم تكتمل حولها البارات
   if (limit < SwingStrength) limit = SwingStrength;

   // حلقة تكرارية لمسح الشموع واكتشاف نموذج الفراكتل
   for(int i = limit; i >= SwingStrength; i--)
   {
      bool isHigh = true;
      bool isLow = true;

      // فحص الشموع المحيطة (يمين ويسار الشمعة الحالية)
      for(int j = 1; j <= SwingStrength; j++)
      {
         if(high[i] <= high[i - j] || high[i] <= high[i + j]) isHigh = false;
         if(low[i] >= low[i - j] || low[i] >= low[i + j]) isLow = false;
      }

      // تسجيل القمة أو القاع إذا اكتمل الشرح
      if(isHigh) HighBuffer[i] = high[i];
      else       HighBuffer[i] = EMPTY_VALUE;
      
      if(isLow)  LowBuffer[i] = low[i];
      else       LowBuffer[i] = EMPTY_VALUE;
   }

   return(rates_total);
}
//+------------------------------------------------------------------+