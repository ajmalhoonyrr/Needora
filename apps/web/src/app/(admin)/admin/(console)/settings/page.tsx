import { PageHeader, Card, Split } from "@/components/admin/ui";
import { ConfirmAction, Toggle } from "@/components/admin/interactive";
import { TextField, SelectField } from "@/components/ui/FormFields";
import { generalSettings, languages, currencies, settingSwitches } from "@/data/admin-staff";
import BottomCards from "../staff/_components/BottomCards";

// A-19 System Settings
export default function SettingsPage() {
  return (
    <>
      <PageHeader
        title="System Settings"
        text="Platform-wide configuration"
        actions={<ConfirmAction label="Save changes" variant="primary" title="Save system settings" done="Settings saved" confirmLabel="Save" />}
      />

      <Split
        side={
          <Card title="Switches">
            <div className="divide-y divide-[#eef2f8]">
              {settingSwitches.map((s) => (
                <Toggle key={s.label} label={s.label} text={s.text} defaultOn={s.on} />
              ))}
            </div>
          </Card>
        }
      >
        <Card title="General">
          <div className="grid gap-4 sm:grid-cols-2">
            <TextField label="Platform name" name="platformName" defaultValue={generalSettings.platformName} />
            <TextField label="Support email" name="supportEmail" type="email" defaultValue={generalSettings.supportEmail} />
            <SelectField label="Default language" name="language" placeholder="Select language" options={languages} defaultValue={generalSettings.language} />
            <SelectField label="Currency" name="currency" placeholder="Select currency" options={currencies} defaultValue={generalSettings.currency} />
          </div>
        </Card>
      </Split>

      <BottomCards />
    </>
  );
}
