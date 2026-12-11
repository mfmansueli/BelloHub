# Services build: strings for the copy pass (2026-12-10)

The services canvas (`servicos-editor-2026-12`, D256-D262) was built on `fix/golive-services`. Every key below exists in
all 14 localizations as an implementation draft (`check-strings.sh --final` passes); es-419 and en-GB are derived. The
`bellohub-copywriter` and `bellohub-translator` passes decide the words. `w10-services-editor.json` already had one
copywriter pass (30 native fixes); the copy pass (LANG-59, docs/07 §4.27) and the native pass (LANG-60, §4.28) have since covered all three
batches. The English below is current.

Flagged by the canvas for the copywriter: "Definir valores" vs "Colocar valores" (shipped draft: Set prices / Definir
valores); "A cliente vê" vs "O cliente vê" or "Na sua página: …" (pick one gender across the 14 localizations);
"opcional" vs "se quiser" (the price card's private value); "Como aparece na página" vs "Na página".

Batches: `Config/Locale/strings/w10-services-booking.json` (Booking page, Home, Ready, Set prices, the chip),
`w10-services-editor.json` (list, price card, editors, categories, add-ons), `services-onboarding.json` (setup).

## Config/Locale/strings/w10-services-booking.json
- new `valueMissing.chip`: No price
- new `goOnline.missing.name`: your name
- new `goOnline.missing.link`: your link
- new `goOnline.missing.prices`: your services' prices
- new `goOnline.missing.services`: a service
- new `goOnline.missing.hours`: your hours
- new `goOnline.missing.address`: your address
- new `goOnline.missing.area`: the area you cover
- new `bookingSettings.live.needs`: Your page still needs %@.
- new `bookingSettings.live.noValue`: Clients can't book until your services have prices.
- new `bookingSettings.live.allOff`: Clients can't book until you switch on a service.
- new `bookingSettings.live.noTime`: Clients can't book until a service has a duration.
- new `bookingSettings.live.noServices`: Clients can't book until you add a service.
- new `goOnline.seeMissing`: See what's missing
- new `bookingSettings.missingLine`: {'one': '%lld item missing to go online', 'other': '%lld items missing to go online'}
- new `bookingSettings.link.notOnlineMissing`: {'one': 'Not online yet · %lld item missing', 'other': 'Not online yet · %lld items missing'}
- new `publish.blocked.noBookable`: Online, but clients can't book until a service is switched on and has a price.
- new `publish.status.cantBook`: Online, but clients can't book yet: no service is switched on with a price.
- new `readiness.name`: Your name
- new `readiness.name.hint`: Add your name or your business name
- new `readiness.services.review`: {'one': 'Set %lld more price whenever you like', 'other': 'Set %lld more prices whenever you like'}
- new `readiness.services.pricesNext`: Set the prices before going online
- new `readiness.services.setPrices`: Set your services' prices
- new `readiness.services.none`: Add a service clients can book
- new `readiness.services.allOff`: Switch on a service
- new `readiness.services.noTime`: Set how long a service takes
- new `home.pageOffline.setPrices`: Set your services' prices. Then just go online.
- new `home.pageOffline.missing`: Still missing: %@.
- new `setPrices.open`: Set prices
- new `setPrices.title`: Set prices
- new `setPrices.save`: Save
- new `setPrices.next`: Next
- new `setPrices.intro`: Type the price of each service. Anything left empty stays “No price”.
- new `setPrices.footnote`: Rather agree on the price with each client? Open the service and choose “On request”.
- new `setPrices.empty`: Every service has its price.
- new `setPrices.error.load`: Couldn't open your services. Unlock your iPhone and try again.
- new `toast.setPrices.saved`: Prices saved
## Config/Locale/strings/w10-services-editor.json
- new `services.priceCard.price`: Price
- new `services.priceCard.priceJustForYou`: Price · just for you (optional)
- new `services.priceCard.onPage`: How it shows on your page
- new `services.priceCard.lowestOption`: The lowest option's price
- new `services.priceCard.sees`: Clients see: %@
- new `services.priceCard.appearsWhenTyped`: Clients see the price as soon as you add it.
- new `services.priceCard.offUntilValue`: Clients won't see this service until you add a price.
- new `services.priceCard.onRequest`: Price on request
- new `services.priceCard.noPrice`: Clients see the service without a price.
- new `services.priceCard.mode.show`: Show price
- new `services.priceCard.mode.startingFrom`: From
- new `services.priceCard.mode.onRequest`: On request
- new `services.priceCard.mode.hide`: Don't show
- new `services.editor.saveAction`: Save
- new `services.editor.addTo`: Add to service
- new `services.editor.addTo.optionsDetail`: Sizes, areas or lengths, each with its own price
- new `services.editor.addTo.extraTimeDetail`: Prep, clean-up and processing time
- new `services.reminders.title`: Follow-up and care
- new `services.contra.summaryMore`: %@ +%lld
- new `services.timing.title`: Extra time
- new `services.timing.remove`: Remove extra time
- new `services.options.remove`: Remove options
- new `services.delete.switchOff`: Switch off instead
- new `services.package.note`: Information only: the app doesn't charge or track paid sessions. Whoever books it gets a plan of %lld sessions in their record.
- new `addOns.editor.price`: Extra price
- new `addOns.editor.onPage`: On your page: %@
- new `addOns.row.with`: with %@
- new `addOns.row.withEvery`: with every service
- new `addOns.row.off`: Switched off
- new `services.row.off`: Switched off
- new `services.add.addOn.detail`: Something clients can add when they book
- new `services.reorder`: Reorder
- new `services.blockMenu.newService`: New service here
- new `services.blockMenu.label`: Actions for %@
- new `services.invitation.title`: Your services came with the basics
- new `services.invitation.message`: Set the prices and adjust what you like: follow-up, photos, aftercare.
- new `services.invitation.setPrices`: Set prices
## Config/Locale/strings/services-onboarding.json
- new `onb.services.laterNote`: You can adjust prices and details later, in Services.
- new `onb.service.laterNote`: You can adjust the price, follow-up, photos and aftercare later, in Services.
## changed elsewhere
- `services.badge.inactive` (s5-services.json, English unchanged): Switched off
- `services.switchOff` (s5-services.json, English unchanged): Switch off
- `services.price.onRequest` (s5-services.json, English unchanged): On request
- `services.delete.message` (s5-services.json, English unchanged): Visits and records keep its name. To only stop offering it, switch it off.
- `services.editor.offeredHint` (s5-services.json, English unchanged): Off hides it from your calendar and page. Nothing is deleted.
## removed
- `addOns.dismiss`: Dismiss
- `addOns.editor.add`: Save add-on
- `addOns.editor.nameHint`: Offered with every service.
- `addOns.editor.save`: Save add-on
- `addOns.empty.message`: Extras clients pick when they book, like a brow tint.
- `addOns.empty.title`: No add-ons yet
- `addOns.footer`: Clients see the prices; nothing is charged in the app.
- `addOns.preview.chip`: %1$@ +%2$@
- `addOns.preview.message`: They add extras to the service and see the new time and price.
- `addOns.preview.title`: What clients see
- `addOns.retry`: Try again
- `addOns.section.yours`: Your add-ons
- `addOns.subtitle`: Extras clients can add when they book.
- `bookingSettings.completePage`: Complete your page: %@
- `bookingSettings.completePage.action`: Open
- `bookingSettings.link.addService`: Add a service
- `bookingSettings.requirements.servicesMissing`: Add at least one active service
- `goOnline.add.hours`: add your hours
- `goOnline.add.link`: choose your link
- `goOnline.add.name`: add your name
- `goOnline.add.place`: say where you see clients
- `goOnline.add.services`: add a service with its time and price
- `home.pageOffline.incomplete`: A few things are missing before clients can book.
- `publish.blocked.needsService`: Online, but no service is switched on, so clients can't book.
- `publish.status.blocked`: Online, but clients cannot book: no service is switched on.
- `serviceCategories.empty.message`: Give any service a category.
- `serviceCategories.empty.title`: No categories yet
- `serviceCategories.intro`: Drag to reorder, here and on your booking page.
- `serviceCategories.row.hint`: Renames this category.
- `serviceCategories.subtitle`: Deleting a category doesn't delete its services.
- `serviceCategories.title`: Categories
- `services.badge.aftercare`: Aftercare
- `services.badge.contraindications`: {'one': '%lld contraindication', 'other': '%lld contraindications'}
- `services.badge.followUp`: Follow-up %@
- `services.badge.patchTest`: Patch test
- `services.badge.photos`: Photos
- `services.contra.change`: Change
- `services.contra.choose`: Choose what to warn about
- `services.editor.priceVisibility`: Price on your booking page
- `services.editor.save`: Save service
- `services.link.addOns`: Add-ons
- `services.link.addOns.subtitle`: Extras clients can add to a visit
- `services.link.categories`: Categories
- `services.link.categories.order`: Order and names
- `services.link.categories.subtitle`: Rename or delete them
- `services.link.products`: Products
- `services.link.products.subtitle`: What you use and recommend
- `services.options.hintFrom`: Your booking page shows “From %@”.
- `services.package.onPage`: On your page
- `services.package.planHint`: When a client books it, their record gets a treatment plan of %lld sessions. You'll see which one they're on.
- `services.package.priceHint`: For information only: the app doesn't charge clients or track paid sessions.
- `services.package.save`: Save package
- `services.price.hidden`: Price hidden
- `services.priceMode.hide`: Hide price
- `services.priceMode.onRequest`: Price on request
- `services.priceMode.show`: Show price
- `services.priceMode.startingFrom`: Starting from
- `services.timing.disclosure`: Extra time (optional)
- `services.timing.example`: Example: a 75-min color with 30 min of processing fits a 20-min bangs trim.
- `toast.onboarding.suggestionsUpdatedWithoutPrices`: Suggestions updated. New currency: set your prices again.