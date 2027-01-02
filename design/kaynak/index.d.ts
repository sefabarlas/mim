/** window.Mim: her işlev HTML metni döndürür. Önizleme ve ekran taslakları içindir; uygulama Flutter ile yazılır. */
type Oncelik = 'dusuk' | 'orta' | 'yuksek';
type Renk = 'gri' | 'kiraz' | 'kiremit' | 'bal' | 'cam' | 'deniz' | 'gok' | 'mor';
export interface LogoProps { tur?: 'isaret'; boy?: number }
export interface IconProps { ad: string; boy?: number }
export interface ButtonProps { ad: string; tur?: 'ana' | 'ikincil' | 'metin' | 'tehlike'; ikon?: string; kucuk?: boolean; tam?: boolean; kapali?: boolean; basili?: boolean }
export interface IconButtonProps { ikon: string; ad: string }
export interface AddButtonProps {}
export interface TaskRingProps { durum?: 'bos' | 'bekliyor' | 'tamam'; boy?: number }
export interface TagLabelProps { ad: string; renk?: Renk }
export interface PriorityMarkProps { duzey: Oncelik; yalniz?: boolean }
export interface TaskItemProps { ad: string; zaman?: string; durum?: 'bos' | 'bekliyor' | 'tamam'; geciken?: boolean; tekrar?: string; alt?: string; oncelik?: Oncelik; liste?: string; ortak?: boolean; kim?: string; etiketler?: TagLabelProps[] }
export interface FocusTaskProps { ust: string; ad: string; alt?: string; ortak?: boolean; durum?: 'bekliyor'; eylemler?: string[]; oturuyor?: boolean }
export interface SubtaskItemProps { ad: string; tamam?: boolean }
export interface ChipProps { ad: string; ikon?: string; sil?: boolean; bos?: boolean; secili?: boolean }
export interface QuickAddProps { parcalar?: (string | { mim: string })[]; cipler?: ChipProps[]; secenekler?: ('zaman' | 'liste' | 'etiket' | 'oncelik' | 'kim')[]; dinliyor?: boolean; ses?: boolean; klavyesiz?: boolean; yeniden?: boolean; mesaj?: string; eylem?: string }
export interface SectionHeaderProps { ad: string; sayi?: number; geciken?: boolean }
export interface AppBarProps { ad: string; alt?: string; ince?: boolean; geri?: boolean; eylemler?: IconButtonProps[] }
export interface TabBarProps { secili: 'bugun' | 'gelen' | 'yaklasan' | 'listeler'; rozet?: Record<string, number> }
export interface SwitchProps { ad: string; acik?: boolean }
export interface SettingRowProps { ad: string; alt?: string; ikon?: string; deger?: string; anahtar?: boolean; tehlike?: boolean; sabit?: boolean }
export interface SettingGroupProps { satirlar: SettingRowProps[] }
export interface TextFieldProps { etiket?: string; deger?: string; ipucu?: string; yardim?: string; hata?: string; odak?: boolean; arama?: boolean }
export interface BottomSheetProps { ad: string; icerik?: string }
export interface UndoBarProps { metin: string }
export interface NoticeProps { ad: string; metin: string; eylem?: string; ikon?: string }
export interface EmptyStateProps { ad: string; metin: string; eylem?: string; ikon?: string; mim?: boolean; tamam?: boolean; ornekler?: { ad: string; sonuc: string; ikon?: string }[]; dip?: string }
export interface TipProps { ad: string; metin: string; eylem?: string; ikon?: string }
export interface PermissionStepProps { no: number; ad: string; metin: string; eylem?: string; tamam?: boolean }
export interface ReminderCardProps { saat: string; ad: string; metin?: string; eylemler?: string[] }
export interface HomeWidgetProps { ad: string; alt: string; genislik?: number; ses?: boolean; gorevler: { ad: string; zaman?: string; geciken?: boolean }[] }
