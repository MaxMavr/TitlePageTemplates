\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{mephi}[2026/12/16 MEPhI title pages and assignments]
\LoadClass[12pt,a4paper]{article}
\input{assets/style}

\ExplSyntaxOn

\input{assets/mephi-fields}

\tl_new:N \g__mephi_template_tl
\tl_new:N \g__mephi_template_kind_tl
\tl_new:N \g__mephi_rows_tl
\tl_new:N \g__mephi_sources_tl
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
    { Укажите~шаблон~командой~\token_to_str:N \template~перед~выводом~формы. }
\msg_new:nnn { mephi } { workplan-template-only }
    { Окружение~«#1»~доступно~в~заданиях~на~НИР,~УИР~и~практику. }
\msg_new:nnn { mephi } { workplan-only }
    { Команда~#1~доступна~внутри~окружения~workplan. }
\msg_new:nnn { mephi } { too-many-pages }
    { Задание~занимает~#1~стр.,~допустимо~не~более~2~стр. }
\cs_new_protected:Npn \__mephi_select_template:nn #1#2
{
    \tl_gset:Nn \g__mephi_template_tl {#1}
    \tl_gset:Nn \g__mephi_template_kind_tl {#2}
}
\NewDocumentCommand \template { m }
{
    \prop_get:NnNTF \c__mephi_templates_prop {#1} \l_tmpa_tl
        { \exp_last_unbraced:NV \__mephi_select_template:nn \l_tmpa_tl }
        { \msg_fatal:nnn { mephi } { unknown-template } {#1} }
}

\NewDocumentCommand \worktype   { m } { \__mephi_set_text:Nn   \WorkType       {#1} }
\NewDocumentCommand \sectionlabel { m } { \__mephi_set_text:Nn \WorkType       {#1} }
\NewDocumentCommand \topic      { m } { \__mephi_set_text:Nn   \WorkTitle      {#1} }
\NewDocumentCommand \subtitle   { m } { \__mephi_set_text:Nn   \WorkSubtitle   {#1} }
\NewDocumentCommand \variant    { m } { \TitlePageData { variant = {#1} } }
\NewDocumentCommand \student    { m } { \__mephi_set_person:Nn \StudentName    {#1} }
\NewDocumentCommand \group      { m } { \__mephi_set_group:Nn  \StudentGroup   {#1} }
\NewDocumentCommand \teacher    { m } { \__mephi_set_person:Nn \TeacherName    {#1} }
\NewDocumentCommand \workyear   { m } { \__mephi_set_year:Nn   \WorkYear       {#1} }
\NewDocumentCommand \supervisor { m } { \__mephi_set_person:Nn \SupervisorName {#1} }
\NewDocumentCommand \consultant { m } { \__mephi_set_person:Nn \ConsultantName {#1} }
\NewDocumentCommand \udc        { m } { \__mephi_set_udc:Nn    \UDCNumber      {#1} }

\NewDocumentCommand \institute  { m } { \__mephi_set_text:Nn \Institute  {#1} }
\NewDocumentCommand \department { m } { \__mephi_set_text:Nn \Department {#1} }
\NewDocumentCommand \program    { m } { \__mephi_set_text:Nn \Program    {#1} }
\NewDocumentCommand \city       { m } { \__mephi_set_text:Nn \WorkCity   {#1} }
\NewDocumentCommand \logo { m }
    { \__mephi_set_path:Nnn \TitleLogoPath {логотипа} {#1} }

\NewDocumentCommand \issuedate { m }
    { \__mephi_set_date:Nnn \TaskIssueDate {Задание~выдано} {#1} }
\NewDocumentCommand \duedate { m }
    { \__mephi_set_date:Nnn \TaskDueDate {Сдать~до} {#1} }
\NewDocumentCommand \approvaldate { m }
    { \__mephi_set_date:Nnn \TaskApprovalDate {Утверждено} {#1} }

\NewDocumentCommand \workplace { m }
    { \__mephi_set_text:Nn \TaskWorkplace {#1} }
\NewDocumentCommand \departmenthead { m }
    { \__mephi_set_person:Nn \TaskDepartmentHeadName {#1} }
\NewDocumentCommand \cosupervisor { m }
    { \__mephi_set_person:Nn \TaskCosupervisorName {#1} }
\NewDocumentCommand \supervisorposition { m }
    { \__mephi_set_text:Nn \TaskSupervisorPosition {#1} }
\NewDocumentCommand \cosupervisorposition { m }
    { \__mephi_set_text:Nn \TaskCosupervisorPosition {#1} }
\NewDocumentCommand \consultantposition { m }
    { \__mephi_set_text:Nn \TaskConsultantPosition {#1} }

\NewDocumentCommand \analytical     { +m } { \__mephi_set_text:Nn \TaskAnalytical     {#1} }
\NewDocumentCommand \theoretical    { +m } { \__mephi_set_text:Nn \TaskTheoretical    {#1} }
\NewDocumentCommand \technologies   { +m } { \__mephi_set_text:Nn \TaskTechnologies   {#1} }
\NewDocumentCommand \tools          { +m } { \__mephi_set_text:Nn \TaskTools          {#1} }
\NewDocumentCommand \implementation { +m } { \__mephi_set_text:Nn \TaskImplementation {#1} }
\NewDocumentCommand \validation     { +m } { \__mephi_set_text:Nn \TaskValidation     {#1} }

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

\NewDocumentEnvironment { workplan } {}
{
    \__mephi_require_workplan_template:n {workplan}
    \bool_set_true:N \l__mephi_in_workplan_bool
    \ignorespaces
}
{ \ignorespacesafterend }

\NewDocumentCommand \worksection { m }
{
    \__mephi_require_workplan:N \worksection
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    % Если план начался с отдельных работ, нумерация разделов продолжает их.
    \int_compare:nNnT { \g__mephi_section_int } = {0}
        { \int_gset_eq:NN \g__mephi_section_int \g__mephi_row_int }
    \int_gincr:N \g__mephi_section_int
    \int_gzero:N \g__mephi_row_int
    \tl_gput_right:Ne \g__mephi_rows_tl
    {
        \exp_not:N \TaskGroup { \int_use:N \g__mephi_section_int . }
        { \exp_not:N \textbf { \exp_not:V \l__mephi_work_tl } }
    }
    \ignorespaces
}

\NewDocumentCommand \work { +m +m m O{} }
{
    \__mephi_require_workplan:N \work
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    \__mephi_set_text:Nn \l__mephi_report_tl {#2}
    \__mephi_set_date:Nnn \l__mephi_deadline_tl {Срок} {#3}
    \__mephi_set_date:Nnn \l__mephi_completion_tl {Дата~выполнения} {#4}
    \int_gincr:N \g__mephi_row_int
    \tl_gput_right:Ne \g__mephi_rows_tl
    {
        \exp_not:N \TaskRow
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
\NewDocumentEnvironment { sources } { +b }
{
    \__mephi_require_workplan_template:n {sources}
    \__mephi_set_text:Nn \l__mephi_work_tl {#1}
    \tl_gput_right:NV \g__mephi_sources_tl \l__mephi_work_tl
}
{ \ignorespacesafterend }

\NewDocumentCommand \printform {}
{
    \tl_if_empty:NT \g__mephi_template_tl
        { \msg_fatal:nn { mephi } { missing-template } }
    \tl_if_eq:NnT \g__mephi_template_kind_tl {workplan}
    {
        \tl_if_empty:NF \g__mephi_rows_tl
            { \exp_args:Ne \TaskData { rows = { \exp_not:V \g__mephi_rows_tl } } }
        \exp_args:Ne \TaskData { literature = { \exp_not:V \g__mephi_sources_tl } }
    }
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

\cs_new_eq:NN \makeform \printform

\ExplSyntaxOff

\InputIfFileExists{profile.tex}{}{}
