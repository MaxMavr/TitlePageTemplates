\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{mephi}[2026/12/16 MEPhI title pages and assignments]
\LoadClass[12pt,a4paper]{article}
\input{assets/form-data.def}
\RequirePackage{assets/page-layout}
\input{assets/guides}
\RequirePackage{assets/form-layout}
\RequirePackage{assets/field-handlers}
\input{data/mephi}

\ExplSyntaxOn

\tl_new:N \g__mephi_template_tl
\tl_new:N \g__mephi_template_kind_tl
\tl_new:N \l__mephi_work_tl
\tl_new:N \l__mephi_report_tl
\tl_new:N \l__mephi_deadline_tl
\tl_new:N \l__mephi_completion_tl
\int_new:N \g__mephi_section_int
\int_new:N \g__mephi_row_int
\bool_new:N \l__mephi_in_workplan_bool

% Имя шаблона, путь к макету в templates и тип документа.
\prop_const_from_keyval:Nn \c__mephi_templates_prop
{
    general             = {{general}{page}},
    general-no-subtitle = {{general-no-subtitle}{page}},
    compact             = {{compact}{page}},
    compact-no-subtitle = {{compact-no-subtitle}{page}},
    section             = {{section}{page}},
    section-no-subtitle = {{section-no-subtitle}{page}},
    nir-pz              = {{nir/pz}{page}},
    nir-rspz            = {{nir/rspz}{page}},
    nir-task            = {{nir/task}{workplan}},
    uir-pz              = {{uir/pz}{page}},
    uir-rspz            = {{uir/rspz}{page}},
    uir-task            = {{uir/task}{workplan}},
    practice-report     = {{practice/report}{page}},
    practice-task       = {{practice/task}{workplan}},
    vkr-title           = {{vkr/title}{page}},
    vkr-pz              = {{vkr/pz}{page}},
    vkr-task            = {{vkr/task}{assignment}}
}

\msg_new:nnn { mephi } { unknown-template }
    { Шаблон~«#1»~неизвестен.~Сверьте~его~название~с~примером~из~examples. }
\msg_new:nnn { mephi } { missing-template }
    { Укажите~шаблон~командой~\token_to_str:N \mephiTemplate~перед~выводом~формы. }
\msg_new:nnn { mephi } { workplan-template-only }
    { Окружение~«#1»~доступно~в~заданиях~на~НИР,~УИР~и~практику. }
\msg_new:nnn { mephi } { workplan-only }
    { Команда~#1~доступна~внутри~окружения~mephiWorkPlan. }
\msg_new:nnn { mephi } { too-many-pages }
    { Задание~занимает~#1~стр.,~допустимо~не~более~2~стр. }
\cs_new_protected:Npn \__mephi_select_template:nn #1#2
{
    \tl_gset:Nn \g__mephi_template_tl {#1}
    \tl_gset:Nn \g__mephi_template_kind_tl {#2}
}
\NewDocumentCommand \mephiTemplate { m }
{
    \prop_get:NnNTF \c__mephi_templates_prop {#1} \l_tmpa_tl
        { \exp_last_unbraced:NV \__mephi_select_template:nn \l_tmpa_tl }
        { \msg_fatal:nnn { mephi } { unknown-template } {#1} }
}

% Команды для заполнения бланка и общих настроек.
\NewDocumentCommand \mephiOvertitle { m }
{
    \__mephi_set_text:Nn \WorkOvertitle {#1}
    \bool_set_true:N \l__mephi_overtitle_set_bool
}
\NewDocumentCommand \mephiTitle { m }
    { \__mephi_set_text:Nn \WorkTitle {#1} }
\NewDocumentCommand \mephiSubtitle { m }
{
    \__mephi_set_text:Nn \WorkSubtitle {#1}
    \bool_set_true:N \l__mephi_subtitle_set_bool
}
\NewDocumentCommand \mephiVariant       { m } { \__mephi_set_variant:Nn      \WorkVariant           {#1} }
\NewDocumentCommand \mephiStudent       { m } { \__mephi_set_person_name:Nn  \StudentName           {#1} }
\NewDocumentCommand \mephiGroup         { m } { \__mephi_set_group:Nn        \StudentGroup          {#1} }
\NewDocumentCommand \mephiTeacher       { m } { \__mephi_set_person_name:Nn  \TeacherName           {#1} }
\NewDocumentCommand \mephiYear          { m } { \__mephi_set_year:Nn         \WorkYear              {#1} }
\NewDocumentCommand \mephiSupervisor    { m } { \__mephi_set_person_name:Nn  \SupervisorName        {#1} }
\NewDocumentCommand \mephiConsultant    { m } { \__mephi_set_person_name:Nn  \ConsultantName        {#1} }
\NewDocumentCommand \mephiUDC           { m } { \__mephi_set_udc:Nn          \WorkUDC               {#1} }

% Комиссия и оценки.
\NewDocumentCommand \mephiCommissionChair { m }
    { \__mephi_set_person_name:Nn \CommissionChairName {#1} }
\NewDocumentCommand \mephiCommissionMemberOne { m }
    { \__mephi_set_person_name:Nn \CommissionMemberOneName {#1} }
\NewDocumentCommand \mephiCommissionMemberTwo { m }
    { \__mephi_set_person_name:Nn \CommissionMemberTwoName {#1} }
\NewDocumentCommand \mephiCommissionMemberThree { m }
    { \__mephi_set_person_name:Nn \CommissionMemberThreeName {#1} }

\NewDocumentCommand \mephiSupervisorScore { m }
    { \__mephi_store_trimmed:Nn \SupervisorScore {#1} }
\NewDocumentCommand \mephiConsultantScore { m }
    { \__mephi_store_trimmed:Nn \ConsultantScore {#1} }
\NewDocumentCommand \mephiFinalScore { m }
    { \__mephi_store_trimmed:Nn \FinalScore {#1} }
\NewDocumentCommand \mephiECTSGrade { m }
    { \__mephi_store_trimmed:Nn \ECTSGrade {#1} }

\NewDocumentCommand \mephiInstitute     { m } { \__mephi_set_text:Nn         \Institute             {#1} }
\NewDocumentCommand \mephiDepartment    { m } { \__mephi_set_text:Nn         \Department            {#1} }
\NewDocumentCommand \mephiProgram       { m } { \__mephi_set_text:Nn         \Program               {#1} }
\NewDocumentCommand \mephiCity          { m } { \__mephi_set_text:Nn         \WorkCity              {#1} }
\NewDocumentCommand \mephiLogo { m }
    { \__mephi_set_path:Nnn \TitleLogoPath {логотипа} {#1} }

\NewDocumentCommand \mephiIssueDate { m }
    { \__mephi_set_date:Nnn \TaskIssueDate {Задание~выдано} {#1} }
\NewDocumentCommand \mephiDueDate { m }
    { \__mephi_set_date:Nnn \TaskDueDate {Сдать~до} {#1} }
\NewDocumentCommand \mephiApprovalDate { m }
    { \__mephi_set_date:Nnn \TaskApprovalDate {Утверждено} {#1} }
\NewDocumentCommand \mephiDefenseDate { m }
    { \__mephi_set_date:Nnn \DefenseDate {Дата~защиты} {#1} }

\NewDocumentCommand \mephiWorkplace { m }
    { \__mephi_set_text:Nn \TaskWorkplace {#1} }
\NewDocumentCommand \mephiDepartmentHead { m }
    { \__mephi_set_person_name:Nn \TaskDepartmentHeadName {#1} }
\NewDocumentCommand \mephiCosupervisor { m }
    { \__mephi_set_person_name:Nn \TaskCosupervisorName {#1} }
\NewDocumentCommand \mephiSupervisorPosition { m }
    { \__mephi_set_text:Nn \TaskSupervisorPosition {#1} }
\NewDocumentCommand \mephiCosupervisorPosition { m }
    { \__mephi_set_text:Nn \TaskCosupervisorPosition {#1} }
\NewDocumentCommand \mephiConsultantPosition { m }
    { \__mephi_set_text:Nn \TaskConsultantPosition {#1} }

\NewDocumentCommand \mephiAnalytical    { +m } { \__mephi_set_text:Nn         \TaskAnalyticalSection {#1} }
\NewDocumentCommand \mephiTheoretical   { +m } { \__mephi_set_text:Nn         \TaskTheoreticalSection {#1} }
\NewDocumentCommand \mephiTechnologies  { +m } { \__mephi_set_text:Nn         \TaskTechnologies      {#1} }
\NewDocumentCommand \mephiTools         { +m } { \__mephi_set_text:Nn         \TaskTools             {#1} }
\NewDocumentCommand \mephiImplementation { +m } { \__mephi_set_text:Nn         \TaskPracticalSection  {#1} }
\NewDocumentCommand \mephiValidation    { +m } { \__mephi_set_text:Nn         \TaskValidationSection {#1} }

\cs_new_protected:Npn \__mephi_require_workplan_template:n #1
{
    \tl_if_eq:NnF \g__mephi_template_kind_tl {workplan}
        { \msg_fatal:nnn { mephi } { workplan-template-only } {#1} }
}

\cs_new_protected:Npn \__mephi_require_workplan:N #1
{
    \bool_if:NF \l__mephi_in_workplan_bool
        { \msg_fatal:nnn { mephi } { workplan-only } { \token_to_str:N #1 } }
}

\NewDocumentEnvironment { mephiWorkPlan } {}
{
    \__mephi_require_workplan_template:n {mephiWorkPlan}
    \bool_set_true:N \l__mephi_in_workplan_bool
    \ignorespaces
}
{ \ignorespacesafterend }

\NewDocumentCommand \mephiWorkSection { m }
{
    \__mephi_require_workplan:N \mephiWorkSection
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    % Если план начался с отдельных работ, нумерация разделов продолжает их.
    \int_compare:nNnT { \g__mephi_section_int } = {0}
        { \int_gset_eq:NN \g__mephi_section_int \g__mephi_row_int }
    \int_gincr:N \g__mephi_section_int
    \int_gzero:N \g__mephi_row_int
    \tl_gput_right:Ne \g__mephi_work_plan_rows_tl
    {
        \exp_not:N \WorkPlanSectionRow { \int_use:N \g__mephi_section_int . }
        { \exp_not:N \textbf { \exp_not:V \l__mephi_work_tl } }
    }
    \ignorespaces
}

\NewDocumentCommand \mephiWork { +m +m m O{} }
{
    \__mephi_require_workplan:N \mephiWork
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    \__mephi_set_text:Nn \l__mephi_report_tl {#2}
    \__mephi_set_date:Nnn \l__mephi_deadline_tl {Срок} {#3}
    \__mephi_set_date:Nnn \l__mephi_completion_tl {Дата~выполнения} {#4}
    \int_gincr:N \g__mephi_row_int
    \tl_gput_right:Ne \g__mephi_work_plan_rows_tl
    {
        \exp_not:N \WorkPlanRow
        {
            \int_compare:nNnT { \g__mephi_section_int } > {0}
                { \int_use:N \g__mephi_section_int . }
            \int_use:N \g__mephi_row_int .
        }
        { \exp_not:V \l__mephi_work_tl }
        { \exp_not:V \l__mephi_report_tl }
        { \exp_not:V \l__mephi_deadline_tl }
        { \exp_not:V \l__mephi_completion_tl }
    }
    \ignorespaces
}

% Сам список печатает макет. Здесь сохраняются только его пункты.
\NewDocumentEnvironment { mephiSources } { +b }
{
    \__mephi_require_workplan_template:n {mephiSources}
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    \tl_gput_right:NV \WorkPlanSources \l__mephi_work_tl
}
{ \ignorespacesafterend }

\NewDocumentCommand \mephiPrint {}
{
    \tl_if_empty:NT \g__mephi_template_tl
        { \msg_fatal:nn { mephi } { missing-template } }
    \file_input:n { templates/\g__mephi_template_tl.tex }
    \tl_if_eq:NnF \g__mephi_template_kind_tl {page}
    {
        \clearpage
        \int_compare:nNnT { \ReadonlyShipoutCounter } > {2}
            {
                \msg_warning:nne { mephi } { too-many-pages }
                    { \int_eval:n { \ReadonlyShipoutCounter } }
            }
    }
}

\ExplSyntaxOff

\InputIfFileExists{settings.tex}{}{}
