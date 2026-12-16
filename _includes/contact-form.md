```{=html}
<!-- DON'T EDIT. Ask Jack. Sends inquiries to the business email through Web3Forms.com. The access key is in _variables.yml. -->
<form class="contact-form" action="https://api.web3forms.com/submit" method="POST">
  <input type="hidden" name="access_key" value="{{< var web3forms_key >}}">
  <input type="hidden" name="subject" value="New inquiry from the Moss & Mist website">
  <input type="hidden" name="from_name" value="Moss & Mist website">
  <input type="hidden" name="redirect" value="{{< var site_url >}}thanks.html">
  <input type="checkbox" name="botcheck" class="hp" tabindex="-1" autocomplete="off" aria-hidden="true" style="display:none">
  <label for="f-name">Your name</label>
  <input id="f-name" name="name" type="text" required autocomplete="name">
  <label for="f-email">Your email</label>
  <input id="f-email" name="email" type="email" required autocomplete="email">
  <label for="f-type">Type of event</label>
  <input id="f-type" name="event_type" type="text" placeholder="Wedding, birthday, corporate...">
  <label for="f-date">Event date (if you know it)</label>
  <input id="f-date" name="event_date" type="text">
  <label for="f-msg">Tell me about your event</label>
  <textarea id="f-msg" name="message" rows="6" required></textarea>
  <button class="btn" type="submit">Send inquiry</button>
</form>
```
